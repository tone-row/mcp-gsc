"""Bearer-token middleware for the hosted SSE transport.

Wired in by gsc_server._build_authenticated_sse_app when MCP_BEARER_TOKEN is set.
Local stdio and the un-authenticated SSE codepath do not load this module.
"""

import hmac

from starlette.middleware.base import BaseHTTPMiddleware
from starlette.responses import JSONResponse


class BearerAuth(BaseHTTPMiddleware):
    """Constant-time bearer-token check. Skips /healthz so probes can run unauthenticated."""

    def __init__(self, app, *, token: str):
        super().__init__(app)
        if not token:
            raise ValueError("BearerAuth requires a non-empty token")
        self._expected = f"Bearer {token}"

    async def dispatch(self, request, call_next):
        if request.url.path == "/healthz":
            return await call_next(request)
        header = request.headers.get("authorization", "")
        if not hmac.compare_digest(header, self._expected):
            return JSONResponse(
                {"error": "unauthorized"},
                status_code=401,
                headers={"WWW-Authenticate": "Bearer"},
            )
        return await call_next(request)
