#!/usr/bin/env bash
set -euo pipefail

MCP_URL="${ZXKOL_MCP_URL:-https://zxkol.com/api/mcp}"

# 1) Discover an endpoint. No Authorization header is needed for discovery.
curl -sS -X POST "$MCP_URL" \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "find",
      "arguments": {
        "platform": "douyin",
        "query": "账号信息",
        "limit": 5
      }
    }
  }'

printf '\n\n'

# 2) Describe an endpoint returned by find. Replace this with the actual endpoint_id.
ENDPOINT_ID="${ZXKOL_ENDPOINT_ID:-douyin.users.get}"
curl -sS -X POST "$MCP_URL" \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d "{\n    \"jsonrpc\": \"2.0\",\n    \"id\": 2,\n    \"method\": \"tools/call\",\n    \"params\": {\n      \"name\": \"describe\",\n      \"arguments\": {\n        \"endpoint_id\": \"${ENDPOINT_ID}\"\n      }\n    }\n  }"
