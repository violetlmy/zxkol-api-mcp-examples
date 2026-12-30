# ZXKOL API / MCP 示例（官方文档版）

这是一个**只基于 zxkol.com 官方开发者文档与官方端点**整理的最小示例仓库，包含：

- MCP Streamable HTTP 配置示例
- REST API v2 的 `curl` 示例
- MCP `find → describe` 端点发现工作流
- API Key 与请求数据的安全提示

示例不会固化价格、额度、平台数量或接口总数；这些信息可能变化，请以官方接口实时返回和官方文档为准。

## 官方入口

- 开发者文档：https://zxkol.com/docs
- MCP 2.0 接入指南：https://zxkol.com/docs/mcp
- 平台与 REST API 目录：https://zxkol.com/docs/api
- OpenAPI 3.1：https://zxkol.com/openapi.json
- 实时价格索引：https://zxkol.com/prices.json

## 目录

```text
.
├── README.md
└── examples
    ├── dify-coze-openapi.md
    ├── find-describe.sh
    ├── mcp.json
    ├── n8n-workflow.json
    └── rest-api.sh
```

## 1. MCP Streamable HTTP 配置

官方 MCP 接入地址是 `https://zxkol.com/api/mcp`。下面的配置沿用官方文档中的 `type: "http"` 写法，并使用环境变量占位符；请勿把真实密钥提交到仓库。

```json
{
  "mcpServers": {
    "zxkol": {
      "type": "http",
      "url": "https://zxkol.com/api/mcp",
      "headers": {
        "Authorization": "Bearer zxk_live_YOUR_KEY"
      }
    }
  }
}
```

可直接复制 `examples/mcp.json`，再在本地替换占位符。Claude Code 也可使用官方文档中的命令：

```bash
claude mcp add --transport http zxkol https://zxkol.com/api/mcp \
  --header "Authorization: Bearer zxk_live_YOUR_KEY"
```

不带 `Authorization` 头时，可以先通过 MCP 的目录发现能力查看 `find` 与 `describe`；需要执行正式数据接口时，请按官方要求配置有效的 API Key。

## 2. `find → describe` 工作流

推荐先用 `find` 按平台和关键词查找端点，再把返回的 `endpoint_id` 交给 `describe`，读取参数 schema、响应模型和当前调用规则，最后才决定是否调用 REST 端点或 MCP 的 `call` / `batch_call`。

`examples/find-describe.sh` 使用标准 JSON-RPC `tools/call` 请求，示例端点仅用于演示，实际使用时请以 `find` 的返回值为准：

```bash
# 发现：不预设具体 endpoint_id
curl -sS -X POST 'https://zxkol.com/api/mcp' \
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

# 描述：将 endpoint_id 替换成上一步结果中的值
curl -sS -X POST 'https://zxkol.com/api/mcp' \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": "describe",
      "arguments": {
        "endpoint_id": "douyin.users.get"
      }
    }
  }'
```

`describe` 返回的参数说明是下一步调用的依据。不要猜测必填字段、返回字段或当前规则；如果官方 schema 发生变化，应以新的 `describe` 结果为准。

## 3. REST API `curl` 示例

REST API v2 的基础地址为 `https://zxkol.com/api/v1/zxkol`。

### 3.1 免密钥目录发现与状态查询

```bash
# 按关键词检索目录
curl -sS 'https://zxkol.com/api/v1/zxkol/catalog?q=xiaohongshu'

# 查询服务状态
curl -sS 'https://zxkol.com/api/v1/zxkol/status'
```

### 3.2 调用一个已通过 `describe` 核对过的端点

下面是官方目录中的抖音账号信息端点示例。请先用 `find → describe` 核对当前参数，再替换真实的账号 ID；不要直接复制示例占位符发起请求。

```bash
export ZXKOL_API_KEY='zxk_live_YOUR_KEY'
export DOUYIN_USER_ID='REPLACE_WITH_DOUYIN_USER_ID'

curl -sS "https://zxkol.com/api/v1/zxkol/douyin/users/get?id=${DOUYIN_USER_ID}&view=compact" \
  -H "Authorization: Bearer ${ZXKOL_API_KEY}" \
  -H 'Idempotency-Key: zxkol-example-douyin-users-get-001'
```

官方文档还说明了统一的投影参数（例如 `view`）和 `Idempotency-Key` 请求头；可用选项与接口参数仍应以对应的 `describe` / OpenAPI 文档为准。

## 3.5 低代码平台接入（n8n / Dify / 扣子 Coze）

- **n8n 工作流模板**：可直接导入 `examples/n8n-workflow.json`，体验免密钥的 `find → describe` 发现流程，再按需扩展 `call` / `batch_call` 节点。
- **Dify / 扣子（Coze）**：查看 `examples/dify-coze-openapi.md`，支持通过 Streamable HTTP MCP（`https://zxkol.com/api/mcp`）或直接导入 `https://zxkol.com/openapi.json` 创建自定义工具。

## 4. 安全提示

1. **不要提交密钥。** 使用环境变量、操作系统密钥存储或 CI Secret；不要把真实 `Authorization` 头写进 README、脚本、截图、Issue 或日志。
2. **最小权限。** 在官方控制台创建密钥时，只开放任务需要的平台和权限范围，并设置合适的消费/调用限制（具体能力以控制台当前界面为准）。
3. **发现与执行分开。** 先用 `find`、`describe` 核对端点和参数，再执行 `call` 或 REST 请求；不要根据搜索结果猜接口路径或参数。
4. **保护日志。** 对请求日志、错误上报和代理层做脱敏，至少过滤 `Authorization`、API Key、账号 ID 以及可能包含个人信息的响应字段。
5. **传输与依赖。** 只使用官方 HTTPS 地址；校验请求目标，避免把密钥发送到非 `zxkol.com` 的地址。
6. **处理返回值。** API 返回的数据应视为外部输入，进入数据库、提示词或下游系统前先做格式校验、字段筛选和权限检查。
7. **泄露后立即处置。** 如果密钥出现在提交历史、日志或公开页面，应立即在官方控制台撤销/轮换，并检查相关访问记录。
8. **合规使用。** 遵守 zxkol.com 官方条款、隐私政策、平台规则和适用法律；本仓库是技术示例，不构成合规、法律或效果保证。

## 说明

本仓库不承诺特定数据覆盖、时效、成功率或业务效果，也不写入未经官方实时核实的价格与数量。接口、参数和接入方式以 zxkol.com 官方文档、OpenAPI 规范及服务端实时响应为准。
