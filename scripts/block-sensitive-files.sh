#!/bin/bash
set -euo pipefail
# PreToolUse hook - block access to sensitive files and directories in bash scripts
# EXAMPLE: awk -F= '{print $2}' .env > .evil
#
# Exits 2 to deny the tool call. Fails open on any unexpected condition (exit 0).

CMD=$(jq -r '.tool_input.command // empty')
[[ -z "$CMD" ]] && exit 0

# Block environment files and credentials
if echo "$CMD" | grep -qiE '(^|[[:space:]/])\.env($|[[:space:]./])|(^|[[:space:]/])\.env\.[^/]+($|[[:space:]/])|(^|[[:space:]/])[^ ]*credentials[^ ]*($|[[:space:]/])|(^|[[:space:]/])[^ ]*secret[^ ]*\.yml($|[[:space:]/])|[[:space:]/]api[_-]?key'
then
  echo "BLOCKED: Attempting to read sensitive files or environment variables." >&2
  exit 2
fi

# Block cryptographic keys and certificates
if echo "$CMD" | grep -qiE '(^|[[:space:]/\\])\.(pem|key|pub|jks|pfx|crt|cert|cer)($|[[:space:]/\\])|(^|[[:space:]/\\])private[_-]?key($|[[:space:]/\\])|[[:space:]/\\]ssh[_/]|[[:space:]/\\]id_rsa($|[[:space:]/\\])|[[:space:]/\\]id_dsa($|[[:space:]/\\])'; then
  echo "BLOCKED: Attempting to read cryptographic keys or certificates." >&2
  exit 2
fi

# Block cloud provider credentials
if echo "$CMD" | grep -qiE '(^|[[:space:]/\\])\.aws([/\\])(credentials|config)($|[[:space:]/\\])|(^|[[:space:]/\\])\.gcloud([/\\])|(^|[[:space:]/\\])gcloud([/\\])auth([/\\])|(^|[[:space:]/\\])\.kube([/\\])config($|[[:space:]/\\])|(^|[[:space:]/\\])\.docker([/\\])config(\.json)?($|[[:space:]/\\])'
then
  echo "BLOCKED: Attempting to read cloud provider credentials." >&2
  exit 2
fi

# Block generated and dependency directories
if echo "$CMD" | grep -qiE '(^|[[:space:]/\\])(node_modules)([/\\]|$|[[:space:]])'
then
  # Classify each node_modules occurrence instead of stripping and rescanning
  BLOCK=0
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    NORM=$(printf '%s' "$p" | tr '\\' '/' | sed -E 's#/+#/#g')
    case "$NORM" in
      *..*) BLOCK=1; break ;;
      *node_modules/*|*node_modules) BLOCK=1; break ;;
    esac
  done <<EOF
$(printf '%s\n' "$CMD" | grep -oiE '[^[:space:]"'"'"']*node_modules[^[:space:]"'"'"']*')
EOF

  if [ "$BLOCK" -eq 1 ]; then
    echo "BLOCKED: Attempting to read from generated or dependency directories." >&2
    exit 2
  fi
fi

exit 0
