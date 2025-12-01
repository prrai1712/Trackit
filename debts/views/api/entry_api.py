from rest_framework import status
from rest_framework.views import APIView
from rest_framework.response import Response
# debts/views/api/entry_api.py  (append these classes or create file accordingly)
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from debts.controllers.entry_controller import EntryDetailController
from debts.models import Entry
from debts.utils.api_response import generate_success_response, generate_error_response
from debts.utils.auth_mixin import AuthMixin
from django.utils.timezone import now

from debts.serializers.entry_serializers import (
    EntryListSerializer,
    EntryCreateSerializer,
    EntryDetailSerializer
)

from debts.controllers.entry_controller import (
    EntryListController,
    EntryCreateController,
    EntryDetailController
)

from debts.utils.api_response import generate_success_response, generate_error_response
from debts.utils.auth_mixin import AuthMixin


class EntryListAPI(AuthMixin, APIView):
    def get(self, request, user_id):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        request_data = {"user_id": user_id}
        ser = EntryListSerializer(data=request_data)
        ser.is_valid(raise_exception=True)

        controller = EntryListController(
            request_data=request_data,
            headers_data=request.headers,
            payload_token=self.payload
        )
        controller.get_entry_list()

        return Response(generate_success_response(controller.get_result()), status=status.HTTP_200_OK)


class EntryCreateAPI(AuthMixin, APIView):
    def post(self, request, user_id):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        data = request.data.copy()
        data["user_id"] = user_id

        ser = EntryCreateSerializer(data=data)
        ser.is_valid(raise_exception=True)

        controller = EntryCreateController(request_data=data)
        controller.create_entry()

        return Response(generate_success_response(controller.get_result()), status=status.HTTP_200_OK)


class EntryDetailAPI(AuthMixin, APIView):
    def get(self, request, entry_id):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        ser = EntryDetailSerializer(data={"entry_id": entry_id})
        ser.is_valid(raise_exception=True)

        controller = EntryDetailController(request_data={"entry_id": entry_id})
        controller.get_detail()

        return Response(generate_success_response(controller.get_result()), status=status.HTTP_200_OK)

    def delete(self, request, entry_id):
        user = request.user  # 👈 Extracted from token
        try:
            entry = Entry.objects.get(id=entry_id, user=user)
            entry.delete()
            return Response({"success": True, "message": "Entry deleted"})
        except Entry.DoesNotExist:
            return Response({"success": False, "message": "Not found"}, status=404)



class SettleEntryAPI(AuthMixin, APIView):
    def post(self, request, entry_id):
        # require auth
        self.require_authentication()
        try:
            entry = Entry.objects.get(id=entry_id)
        except Entry.DoesNotExist:
            return Response(generate_error_response("Entry not found"), status=status.HTTP_404_NOT_FOUND)

        if entry.is_settled:
            return Response(generate_error_response("Already settled"), status=status.HTTP_400_BAD_REQUEST)

        entry.is_settled = True
        entry.settled_at = now()
        entry.save(update_fields=["is_settled", "settled_at"])
        return Response(generate_success_response({"id": entry.id, "is_settled": True}), status=status.HTTP_200_OK)


class DeleteEntryAPI(AuthMixin, APIView):
    def delete(self, request, entry_id):
        self.require_authentication()
        try:
            entry = Entry.objects.get(id=entry_id)
        except Entry.DoesNotExist:
            return Response(generate_error_response("Entry not found"), status=status.HTTP_404_NOT_FOUND)

        entry.delete()
        return Response(generate_success_response({"id": entry_id}), status=status.HTTP_200_OK)


class UpdatePriorityAPI(AuthMixin, APIView):
    def post(self, request, entry_id):
        auth_error = self.require_authentication()
        if auth_error:
            return auth_error

        priority = request.data.get("priority")
        if priority is None:
            return Response({"success": False, "message": "Priority required"}, status=400)

        try:
            priority = int(priority)
            if priority < 0 or priority > 5:
                raise Exception()
        except:
            return Response({"success": False, "message": "Priority must be 0-5"}, status=400)

        try:
            entry = Entry.objects.get(id=entry_id)
            entry.priority = priority
            entry.save()

            return Response({
                "success": True,
                "message": "Priority updated",
                "data": {"priority": priority}
            })
        except Entry.DoesNotExist:
            return Response({"success": False, "message": "Entry not found"}, status=404)
