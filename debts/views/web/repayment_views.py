from django.views import View
from django.shortcuts import render, get_object_or_404
from debts.models import Entry


class RepaymentPlanView(View):
    def get(self, request):
        entries = Entry.objects.filter(user=request.user)
        return render(request, "debts/repayment_plan.html", {"entries": entries})


class RepaymentDetailView(View):
    def get(self, request, pk):
        entry = get_object_or_404(Entry, pk=pk, user=request.user)
        return render(request, "debts/repayment_detail.html", {"entry": entry})
