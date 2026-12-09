#!/usr/bin/env bash
set -euo pipefail

export CODEX_HOME=$(mktemp --directory)
TOKEN_FILE="${PWD}/secrets/tokens/chatgpt-access-token"
POLL_INTERVAL="${POLL_INTERVAL:-30}"

cat > "$CODEX_HOME/config.toml" <<'EOF'
cli_auth_credentials_store = "file"
EOF

# Authenticate if necessary.
if ! codex login status >/dev/null 2>&1; then
    codex login
fi

sync_token() {
    local token tmp

    token=$(jq -er '.tokens.access_token' \
        "$CODEX_HOME/auth.json") || return 1

    tmp=$(mktemp "${TOKEN_FILE}.XXXXXX")
    chmod 600 "$tmp"
    printf '%s' "$token" > "$tmp"
    mv -f "$tmp" "$TOKEN_FILE"
    chmod 644 "$TOKEN_FILE"
}

sync_token
echo "ChatGPT access token exported to $TOKEN_FILE"

while sleep "$POLL_INTERVAL"; do
    sync_token || echo "Token synchronization failed" >&2
done

