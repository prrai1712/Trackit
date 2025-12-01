from django.views import View
from django.shortcuts import render, redirect, get_object_or_404
from debts.models import Entry


class EntryListView(View):
    def get(self, request):
        entries = Entry.objects.filter(user=request.user)
        return render(request, "debts/debt_details.html", {"entries": entries})


class EntryCreateView(View):
    def get(self, request):
        return render(request, "debts/entry_create.html")

    def post(self, request):
        title = request.POST.get("title")
        amount = request.POST.get("amount")
        entry_type = request.POST.get("entry_type")

        Entry.objects.create(
            user=request.user,
            entry_title=title,
            amount=amount,
            entry_type=entry_type,
        )
        return redirect("entry-list")


class EntryDetailView(View):
    def get(self, request, pk):
        entry = get_object_or_404(Entry, pk=pk, user=request.user)
        return render(request, "debts/entry_details.html", {"entry": entry})
