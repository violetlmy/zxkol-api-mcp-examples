#!/usr/bin/env bash
set -euo pipefail

API_BASE="${ZXKOL_API_BASE:-https://zxkol.com/api/v1/zxkol}"

# Keyless discovery and status endpoints documented by zxkol.com.
curl -sS "$API_BASE/catalog?q=xiaohongshu"
printf '\n\n'
curl -sS "$API_BASE/status"
printf '\n\n'

# For a data endpoint, set the key and a real identifier after checking find -> describe.
: "${ZXKOL_API_KEY:?Set ZXKOL_API_KEY to a key created at zxkol.com}"
: "${DOUYIN_USER_ID:?Set DOUYIN_USER_ID to the account identifier to query}"
curl -sS "$API_BASE/douyin/users/get?id=${DOUYIN_USER_ID}&view=compact" \
  -H "Authorization: Bearer ${ZXKOL_API_KEY}" \
  -H 'Idempotency-Key: zxkol-example-douyin-users-get-001'
printf '\n'
