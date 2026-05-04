#!/bin/sh
set -eu

# Materialize Google credentials from Fly secrets, if provided.
# Two auth modes are supported, in this order of preference:
#
#   1. OAuth — set BOTH GSC_OAUTH_CLIENT_SECRETS_JSON and GSC_OAUTH_TOKEN_JSON
#      Use this when the SA-add bug in Search Console is blocking you, or
#      whenever you want hosted mode to act as your real Google identity.
#      Refresh tokens minted by a Testing-mode OAuth app expire after 7 days
#      — see README "Hosted Deployment" caveats.
#
#   2. Service account — set GSC_SERVICE_ACCOUNT_JSON
#      Cleaner long-term path but currently blocked by Google's "Failed to
#      add user: email address not found" UI bug.
#
# All writes are idempotent (skipped if the target file is already populated)
# so a Fly Volume mount or a redeploy with unchanged secrets won't clobber
# refreshed tokens written by the running server.

# --- OAuth mode ----------------------------------------------------------------
if [ -n "${GSC_OAUTH_CLIENT_SECRETS_JSON:-}" ] && [ -n "${GSC_OAUTH_TOKEN_JSON:-}" ]; then
  : "${GSC_OAUTH_CLIENT_SECRETS_FILE:=/app/client_secrets.json}"
  : "${GSC_CONFIG_DIR:=/app}"
  TOKEN_PATH="$GSC_CONFIG_DIR/token.json"

  if [ ! -s "$GSC_OAUTH_CLIENT_SECRETS_FILE" ]; then
    printf '%s' "$GSC_OAUTH_CLIENT_SECRETS_JSON" > "$GSC_OAUTH_CLIENT_SECRETS_FILE"
    chmod 600 "$GSC_OAUTH_CLIENT_SECRETS_FILE"
  fi
  if [ ! -s "$TOKEN_PATH" ]; then
    mkdir -p "$GSC_CONFIG_DIR"
    printf '%s' "$GSC_OAUTH_TOKEN_JSON" > "$TOKEN_PATH"
    chmod 600 "$TOKEN_PATH"
  fi
  export GSC_OAUTH_CLIENT_SECRETS_FILE GSC_CONFIG_DIR
fi

# --- Service-account mode -----------------------------------------------------
if [ -n "${GSC_SERVICE_ACCOUNT_JSON:-}" ]; then
  : "${GSC_CREDENTIALS_PATH:=/app/service_account.json}"
  if [ ! -s "$GSC_CREDENTIALS_PATH" ]; then
    printf '%s' "$GSC_SERVICE_ACCOUNT_JSON" > "$GSC_CREDENTIALS_PATH"
    chmod 600 "$GSC_CREDENTIALS_PATH"
  fi
  export GSC_CREDENTIALS_PATH
fi

exec uv run --no-sync python gsc_server.py
