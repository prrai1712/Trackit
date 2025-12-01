def generate_success_response(data=None, message="OK"):
    if data is None:
        data = {}
    return {
        "success": True,
        "message": message,
        "data": data,
        "meta": {}
    }


def generate_error_response(message="Error", errors=None, code=None):
    return {
        "success": False,
        "message": message,
        "errors": errors or {},
        "code": code,
    }
