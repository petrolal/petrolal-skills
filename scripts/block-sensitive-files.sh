#!/bin/bash
set -euo pipefail
# PreToolUse hook - block bash commands that read credentials, keys or cloud config.
# EXAMPLE: awk -F= '{print $2}' .env > .evil
#
# Exits 2 to deny the tool call. Fails open on any unexpected condition (exit 0).
#
# Matching is on the command text, so it is deliberately narrow: only patterns that are
# unambiguous in a shell command line, and never a bare word that could appear in prose.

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

exit 0
