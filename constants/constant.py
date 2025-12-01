# constants/constant.py

from django.conf import settings


class Constant:
    """Global constants used across TrackIt project"""

    # ----------------------------------------------
    # 1. Service Names (for logs, analytics etc.)
    # ----------------------------------------------
    class ServiceName:
        LEDGER = "LEDGER"
        REPAYMENT = "REPAYMENT"
        TRACKIT = "TRACKIT"


    # ----------------------------------------------
    # 2. Google Sheet URLs (if needed later)
    # ----------------------------------------------
    class GoogleSheetUrl:
        SAMPLE_SHEET = (
            "https://docs.google.com/spreadsheets/d/sample-url/edit#gid=0"
        )


    # ----------------------------------------------
    # 3. Redis configuration (for future caching)
    # ----------------------------------------------
    class RedisConfig:
        class Cluster:
            COMMAND_ERROR_RETRY_ATTEMPTS = 1
            CLUSTER_ERROR_RETRY_ATTEMPTS = 1
            SOCKET_TIMEOUT = 3


    # ----------------------------------------------
    # 4. Ledger Entry Types
    # ----------------------------------------------
    class EntryType:
        TAKE = "TAKE"   # You gave money → they owe you
        GIVE = "GIVE"   # You owe them


    # ----------------------------------------------
    # 5. Repayment Status
    # ----------------------------------------------
    class RepaymentStatus:
        PENDING = "PENDING"
        COMPLETED = "COMPLETED"
