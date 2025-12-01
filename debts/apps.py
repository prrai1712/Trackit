# debts/apps.py
from django.apps import AppConfig
from django.db.backends.signals import connection_created
from django.db import connection

class DebtsConfig(AppConfig):
    name = "debts"

    def ready(self):
        # When a new DB connection is created, enable SQLite foreign keys
        def _enable_sqlite_foreign_keys(sender, connection, **kwargs):
            # Only for sqlite3 backend
            if connection.vendor == 'sqlite':
                cursor = connection.cursor()
                cursor.execute("PRAGMA foreign_keys = ON;")
                cursor.close()

        connection_created.connect(_enable_sqlite_foreign_keys)
