from django.db import models
from django.conf import settings
from constants.constant import Constant


# =========================================================
#  COMMON BASE MODEL (LIKE CHALLAN PROJECT)
# =========================================================
class CommonModel(models.Model):
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True


# =========================================================
#  USER FINANCIAL PROFILE
# =========================================================
class Profile(CommonModel):
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="profile",
    )

    salary = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    rent = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    expenses = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    essentials = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    def __str__(self):
        return f"Profile({self.user.username})"


# =========================================================
#  SINGLE DEBT / LENDING / BORROWING ENTRY
# =========================================================
class Entry(CommonModel):

    # ---- USER ----
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="entries"
    )

    # ---- FRIEND INFO ----
    friend_name = models.CharField(max_length=255)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    priority = models.IntegerField(default=3) 
    # ---- TYPE (LIKE CHALLAN constants) ----
    entry_type = models.CharField(
        max_length=20,
        choices=[
            (Constant.EntryType.TAKE, "TAKE"),   # They owe me
            (Constant.EntryType.GIVE, "GIVE"),   # I owe them
        ],
        default=Constant.EntryType.TAKE
    )

    # ---- OPTIONAL FIELDS ----
    category = models.CharField(max_length=100, blank=True, null=True)
    notes = models.TextField(blank=True, null=True)

    # ---- STATUS ----
    is_settled = models.BooleanField(default=False)
    settled_at = models.DateTimeField(null=True, blank=True)

    def __str__(self):
        return f"{self.friend_name} | {self.amount} | {self.entry_type}"
