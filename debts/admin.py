from django.contrib import admin
from .models import Entry

@admin.register(Entry)
class EntryAdmin(admin.ModelAdmin):
    list_display = ("friend_name", "amount", "entry_type", "is_settled", "created_at")
    list_filter = ("entry_type", "is_settled", "category")
    search_fields = ("friend_name", "notes")
