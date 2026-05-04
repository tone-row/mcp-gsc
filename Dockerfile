FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim
WORKDIR /app

# Copy dependency files first for layer caching — deps only reinstall when these change
COPY pyproject.toml README.md uv.lock ./
RUN uv sync --no-cache --no-install-project

# Copy application code
COPY gsc_server.py auth_middleware.py entrypoint.sh ./
RUN chmod +x entrypoint.sh

# Hosted-mode defaults. Override MCP_TRANSPORT=stdio for local stdio dev.
#
# GSC_CONFIG_DIR is set unconditionally so every process in the container
# — the running server AND any `fly ssh console` subprocess — agrees on
# where token.json lives. Without this, gsc_server.py's auto-migration
# (intended for uvx installs) sees SCRIPT_DIR/token.json and a different
# default config dir per process, and silently moves the file out from
# under the server the moment anyone SSHes in for diagnostics.
#
# GSC_OAUTH_CLIENT_SECRETS_FILE and GSC_CREDENTIALS_PATH are intentionally
# NOT set here. gsc_server.py fail-fasts on either if explicitly set but
# missing; we want OAuth-mode deploys to leave SA paths unset, and vice
# versa. Entrypoint.sh sets the relevant one based on which Fly secret is
# populated; the OAuth client secret resolves via SCRIPT_DIR fallback.
ENV MCP_TRANSPORT=streamable-http \
    MCP_HOST=0.0.0.0 \
    MCP_PORT=8080 \
    GSC_CONFIG_DIR=/app

EXPOSE 8080

CMD ["./entrypoint.sh"]
