# debts/controllers/dashboard_controller.py

from debts.models import Entry
from django.utils.timezone import localtime
from datetime import datetime
import calendar


def to_float(v):
    try:
        return float(v)
    except:
        return 0.0


class DashboardController:
    def __init__(self, request_data, user):
        self.user = user
        self.user_id = request_data.get("user_id")
        self.salary = float(request_data.get("salary", 0))
        self.rent = float(request_data.get("rent", 0))
        self.expenses = float(request_data.get("expenses", 0))
        self.essentials = float(request_data.get("essentials", 0))
        self._result = None

    def _format_entry(self, entry):
        return {
            "id": entry.id,
            "title": entry.category or entry.friend_name or "",
            "amount": float(entry.amount or 0),
            "entry_type": entry.entry_type,
            "created_at": localtime(entry.created_at).strftime("%Y-%m-%d %H:%M:%S")
            if entry.created_at else None,
        }

    def build(self):
        # -------------------------------------------
        # 1. Base queryset
        # -------------------------------------------
        qs = Entry.objects.filter(user_id=self.user_id)

        # -------------------------------------------
        # 2. Friend Analytics
        # -------------------------------------------
        friend_data = {}

        for e in qs:
            friend = e.friend_name or "Unknown"
            amt = float(e.amount or 0)

            if friend not in friend_data:
                friend_data[friend] = {
                    "borrowed": 0.0,
                    "lent": 0.0,
                    "count": 0
                }

            if e.entry_type == "TAKE":
                friend_data[friend]["borrowed"] += amt
            elif e.entry_type == "GIVE":
                friend_data[friend]["lent"] += amt

            friend_data[friend]["count"] += 1

        friends_you_owe = sorted(
            [{"friend": f, **d} for f, d in friend_data.items() if d["borrowed"] > 0],
            key=lambda x: x["borrowed"], reverse=True
        )[:5]

        friends_owes_you = sorted(
            [{"friend": f, **d} for f, d in friend_data.items() if d["lent"] > 0],
            key=lambda x: x["lent"], reverse=True
        )[:5]

        # -------------------------------------------
        # 3. Totals
        # -------------------------------------------
        borrowed_qs = qs.filter(entry_type="TAKE", is_settled=False)
        lent_qs = qs.filter(entry_type="GIVE", is_settled=False)

        total_borrowed = sum(to_float(x) for x in borrowed_qs.values_list("amount", flat=True))
        total_lent = sum(to_float(x) for x in lent_qs.values_list("amount", flat=True))

        total_entries = qs.count()
        unsettled_count = qs.filter(is_settled=False).count()
        settled_count = qs.filter(is_settled=True).count()

        # -------------------------------------------
        # 4. Last entries
        # -------------------------------------------
        last_entries = [self._format_entry(e) for e in qs.order_by("-created_at")[:5]]

        # -------------------------------------------
        # 5. Monthly totals (last 6 months)
        # -------------------------------------------
        now = datetime.now()
        months = []

        for i in range(5, -1, -1):  
            m = (now.month - i - 1) % 12 + 1
            y = now.year + ((now.month - i - 1) // 12)
            months.append((y, m))

        monthly_data = []

        for y, m in months:
            start = datetime(y, m, 1)
            end = datetime(y + (m // 12), ((m % 12) + 1), 1)

            month_entries = qs.filter(created_at__gte=start, created_at__lt=end)
            amount = sum(to_float(x) for x in month_entries.values_list("amount", flat=True))

            monthly_data.append({
                "month": f"{calendar.month_name[m]} {y}",
                "amount": amount
            })

        # -------------------------------------------
        # 6. Insights
        # -------------------------------------------
        avg_monthly_spend = int(sum(x["amount"] for x in monthly_data) / len(monthly_data))

        saving_percentage = 0
        if self.salary > 0:
            total_spend = self.rent + self.expenses + self.essentials
            saving_percentage = round(((self.salary - total_spend) / self.salary) * 100, 2)

        top_friend = friends_you_owe[0]["friend"] if friends_you_owe else None

        # -------------------------------------------
        # 7. Final result
        # -------------------------------------------
        self._result = {
            "totals": {
                "total_borrowed": float(total_borrowed),
                "total_lent": float(total_lent),
                "total_entries": total_entries,
                "unsettled_count": unsettled_count,
                "settled_count": settled_count,
            },
            "last_entries": last_entries,
            "monthly": monthly_data,
            "friends": {
                "you_owe": friends_you_owe,
                "owes_you": friends_owes_you
            },
            "insights": {
                "avg_monthly_spend": avg_monthly_spend,
                "saving_percentage": saving_percentage,
                "top_friend_to_pay_first": top_friend
            }
        }

        return self._result

    def get_result(self):
        return self._result or {}
