# Dify / 扣子（Coze）/ n8n 快速接入指南

本文件整理如何把 **智选达人 ZXKOL** 的官方 MCP 端点（`https://zxkol.com/api/mcp`）或 OpenAPI 3.1 规范（`https://zxkol.com/openapi.json`）接入常见低代码 Agent 与自动化平台。

> 安全提示：请始终在平台自带的「凭证/密钥管理」中配置你在 `https://zxkol.com/dashboard/api-keys` 生成的 API Key，不要将真实密钥硬编码到公开工作流模板中。

---

## 1. Dify 接入方式

### 方式 A：通过 MCP 扩展接入（推荐）
1. 在 Dify 的 **工具 → MCP** 中新增远程 MCP 服务。
2. 传输类型选择 **Streamable HTTP**，URL 填写：`https://zxkol.com/api/mcp`。
3. 如需正式调用配额，在 Header 中添加 `Authorization: Bearer zxk_live_YOUR_KEY`（替换为你的真实密钥）。
4. 保存后即可发现 `find`、`describe`、`call`、`batch_call`、`account`、`read_more` 等官方工具。

### 方式 B：通过 OpenAPI 导入自定义工具
1. 进入 Dify **工具 → 自定义 → 创建自定义工具**。
2. 点击「从 URL 导入」，填入官方 OpenAPI 地址：`https://zxkol.com/openapi.json`。
3. 鉴权方式选择 **API Key（Bearer）**，在控制台填入你自己的密钥即可在工作流和 Agent 中调用。

---

## 2. 扣子（Coze）接入方式

### 方式 A：通过 MCP / 自定义插件接入
1. 在扣子工作空间进入 **资源库 → 插件 → 创建插件**（或在支持 MCP 扩展的智能体设置中添加远程 MCP）。
2. 若使用 **基于 JSON / OpenAPI 导入**，直接导入 `https://zxkol.com/openapi.json` 或按需要录入目标端点（建议先通过 MCP `find` → `describe` 确认所需 `endpoint_id` 与字段）。
3. 鉴权类型选择 **Header / Bearer Token**，将密钥配置为 `Authorization: Bearer zxk_live_YOUR_KEY`。
4. 在工作流（Workflow）中编排：`接收筛选条件 → 调用 ZXKOL 检索节点 → 输出结构化候选表 → 人工复核`。

---

## 3. n8n 接入方式

1. 直接下载本仓库中的 `examples/n8n-workflow.json`，在 n8n 中选择 **Import from File** 导入。
2. 默认工作流演示了免密钥调用 `find` 与 `describe`（确认接口 schema 和参数）。
3. 需要进一步执行 `call` 或 `batch_call` 时，在 HTTP Request 节点中增加 `Authorization: Bearer {{$env.ZXKOL_API_KEY}}` Header（通过 n8n Credentials 或环境变量注入密钥），并将 `view` 设为 `compact` 以减少返回体积。

---

## 参考入口

- 官方 MCP 文档：https://zxkol.com/docs/mcp
- 官方 REST API 文档：https://zxkol.com/docs/api
- OpenAPI 3.1 规范：https://zxkol.com/openapi.json
- MCP Server Manifest：https://zxkol.com/.well-known/mcp.json
