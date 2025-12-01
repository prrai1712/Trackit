# debts/controllers/repayment_plan_controller.py

from debts.models import Entry
from datetime import datetime
import calendar


def to_float(v):
    try:
        return float(v)
    except:
        return 0.0


def round_500(x):
    if x <= 0:
        return 0.0
    return round(x / 500.0) * 500.0


class RepaymentPlanController:
    def __init__(self, request_data, user):
        self.salary = to_float(request_data.get("salary"))
        self.rent = to_float(request_data.get("rent"))
        self.expenses = to_float(request_data.get("expenses"))
        self.essentials = to_float(request_data.get("essentials"))
        
        self.priorities_input = request_data.get("priorities") or {}
        self.user = user
        self._result = None

    def generate(self):

        if self.salary <= 0:
            self._result = {"error": "Salary must be > 0"}
            return False

        leftover = self.salary - (self.rent + self.expenses + self.essentials)
        leftover = to_float(leftover)

        if leftover < 500:
            self._result = {
                "error": "Leftover per month must be at least ₹500 to generate a meaningful plan.",
                "leftover": leftover
            }
            return False

        # fetch unsettled debts of type TAKE
        debts_qs = Entry.objects.filter(
            user=self.user,
            entry_type="TAKE",
            is_settled=False
        )

        if not debts_qs.exists():
            self._result = {"message": "No unsettled debts found."}
            return True

        # Build debt list
        debts = []
        for d in debts_qs:
            friend = d.friend_name
            amt = to_float(d.amount)

            # priority now comes directly from Entry model field
            pr = int(getattr(d, "priority", 3))
            pr = max(0, min(5, pr))  # ensure valid range (0–5)


            debts.append({
                "friend": friend,
                "remaining": amt,
                "priority": pr  
            })

        debts = [d for d in debts if d["remaining"] > 0.01]
        if not debts:
            self._result = {"message": "No outstanding debt amounts > 0."}
            return True

        plan = []
        now = datetime.now()
        cur_year = now.year
        cur_month = now.month

        MAX_MONTHS = 120
        iterations = 0

        # main month loop
        while any(d["remaining"] > 0.01 for d in debts) and iterations < MAX_MONTHS:
            iterations += 1
            month_name = f"{calendar.month_name[cur_month]} {cur_year}"
            available = leftover
            month_payments = []

            # priority loop
            for priority_level in range(5, -1, -1):
                if available < 500:
                    break

                group = [
                    d for d in debts 
                    if d["priority"] == priority_level and d["remaining"] > 0.01
                ]
                group.sort(key=lambda x: x["remaining"], reverse=True)

                for d in group:
                    if available < 500:
                        break

                    need = d["remaining"]
                    if need <= 0.01:
                        continue

                    pay = min(need, available)
                    pay = round_500(pay)

                    if pay <= 0 and available >= 250:
                        if need <= available:
                            pay = need
                        else:
                            pay = 0

                    if pay <= 0:
                        continue

                    pay = min(pay, d["remaining"], available)
                    pay = round_500(pay) if pay >= 500 else pay

                    if pay <= 0:
                        continue

                    d["remaining"] -= pay
                    available -= pay
                    month_payments.append({"friend": d["friend"], "amount": pay})

                    if available < 500:
                        break

            # merge payments per friend
            merged = {}
            for p in month_payments:
                merged[p["friend"]] = merged.get(p["friend"], 0.0) + p["amount"]

            payments_clean = []
            for f, amt in merged.items():
                amt = round_500(amt) if amt >= 500 else amt
                if amt > 0:
                    payments_clean.append({"friend": f, "amount": amt})

            plan.append({
                "month": month_name,
                "payments": payments_clean
            })

            cur_month += 1
            if cur_month > 12:
                cur_month = 1
                cur_year += 1

        total_debt = sum(to_float(d.amount) for d in debts_qs)

        self._result = {
            "monthly_leftover": round_500(leftover),
            "months_required": len(plan),
            "total_debt": float(total_debt),
            "plan": plan
        }

        return True

    def get_result(self):
        return self._result
