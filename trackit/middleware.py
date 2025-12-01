from django.utils.deprecation import MiddlewareMixin


class NoCacheMiddleware(MiddlewareMixin):
    """
    Prevent browser caching for all pages.
    """
    def process_response(self, request, response):
        response["Cache-Control"] = "no-cache, no-store, must-revalidate"
        response["Pragma"] = "no-cache"
        response["Expires"] = "0"
        return response


class DisableCSRFMiddlewareForAPI(MiddlewareMixin):
    """
    Disable CSRF only for /api/ routes.
    Allows JWT-based API calls without CSRF token.
    """
    def process_request(self, request):
        if request.path.startswith("/api/"):
            setattr(request, '_dont_enforce_csrf_checks', True)
        return None
