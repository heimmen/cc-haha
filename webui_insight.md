# Web UI Session 数据流向分析

## 开发环境拓扑

```mermaid
flowchart TB
    subgraph 开发环境
        Vite["Vite Dev Server
端口: 33056"]

        subgraph WebUI["webui/ React App"]
            Client["client.ts"]
            WSClient["websocket.ts"]
            ChatStore["chatStore.ts"]
            SessionStore["sessionStore.ts"]
        end

        Vite --- WebUI

        subgraph Backend["Backend Server
端口: 33057"]
            Server["server/index.ts
Bun.serve"]
            CORS["CORS middleware"]
            Router["router.ts"]
            SessionsAPI["sessions API"]
            ConversationsAPI["conversations API"]
            WSHandler["ws/handler.ts
translateCliMessage()"]

            Server --> CORS
            Server --> Router
            Router --> SessionsAPI
            Router --> ConversationsAPI
            Server --- WSHandler
        end

        subgraph CLI["CLI 子进程 Bun.spawn"]
            CLIBin["bin/claude-haha"]
            CLIArgs["--output-format stream-json"]
            CLIArgs2["--sdk-url ws://...:33057/sdk/session"]
        end

        subgraph Env["环境变量"]
            VITE_URL["VITE_DESKTOP_SERVER_URL
→ http://127.0.0.1:33057"]
        end

        Client -- "HTTP GET" --> SessionsAPI
        WSClient -- "WS upgrade" --- WSHandler
        Backend --- SDK_WS["SDK WebSocket
ws://localhost:33057/sdk/"] --- CLI
    end

    VITE_URL -.-> Client
```

> **`WS upgrade` 说明**：图中 `WSClient -- "WS upgrade" --- WSHandler` 表示**HTTP 协议升级为 WebSocket 协议**的过程。浏览器向 `ws://127.0.0.1:33057/ws/<sessionId>` 发起一个带 `Upgrade: websocket` 头的 HTTP 请求，服务端（`src/server/index.ts:208`）校验通过后调用 `server.upgrade(req)` 将连接"升级"为 WebSocket 长连接。升级成功后，后续通信不再走 HTTP 请求-响应模式，而是**双向实时**的 WebSocket 帧推送。

## 核心链路：从 CLI 到 Web UI 浏览器的完整路径

### 第一段：CLI 子进程 → ConversationService

**文件**: `src/server/services/conversationService.ts`

1. `ConversationService.startSession()` (L203) 通过 `Bun.spawn` 启动 CLI 子进程
   - 参数包括 `--output-format stream-json` 和 `--sdk-url ws://...`
   - SDK URL 指向 server 自身的 `/sdk/` 路径，供 CLI 反连（L1086-1088）

2. CLI 子进程的标准输出（stdout）由 `readProcessOutputStream()` (L884) 读取
   - 使用 `ReadableStream.getReader()` 逐块读取
   - 每行按 `\n` 分割、trim、过滤空行后记录

3. **关键路径是 SDK WebSocket**：CLI 建立到 server 的 SDK WebSocket 连接后，所有消息通过 `handleSdkPayload()` (L704) 处理
   - SDK 消息类型包括：`assistant`, `user`, `stream_event`, `control_request`, `result`, `system` 等
   - 每条 SDK 消息 `JSON.parse` 后，**同步回调所有注册的 outputCallbacks** (L772-774)

### 第二段：outputCallbacks → WebSocket handler → translateCliMessage

**文件**: `src/server/ws/handler.ts`

1. `bindClientSessionOutput()` (L2425) 注册 callback 到 conversationService
   - 当 SDK 消息到达时，callback 调用 `translateCliMessage(cliMsg, sessionId)` (L2441)

2. `translateCliMessage()` (L1405) 将 CLI 的 SDK 协议格式翻译为前端 `ServerMessage`
   - `stream_event.content_block_start` → `{ type: 'content_start', blockType: 'text'|'tool_use' }`
   - `stream_event.content_block_delta.text_delta` → `{ type: 'content_delta', text: '...' }`
   - `stream_event.content_block_delta.input_json_delta` → `{ type: 'content_delta', toolInput: '...' }`
   - `assistant` → `{ type: 'tool_use_complete', ... }` 或 `{ type: 'error', ... }`
   - `user` → `{ type: 'tool_result', ... }` 和 `{ type: 'user_message_replay', ... }`
   - `control_request` → `{ type: 'permission_request', ... }`
   - `result` → `{ type: 'message_complete', usage }` 或 `{ type: 'error', ... }`
   - `system.init` → `{ type: 'system_notification', subtype: 'init', ... }`
   - `system.status.compacting` → `{ type: 'status', state: 'compacting' }`

3. `sendMessage()` (L1996) 通过 WebSocket 直接 `ws.send(JSON.stringify(message))` 发送给前端
   - 对**该 session 的所有活跃客户端广播**（遍历 `activeSessions.get(sessionId)`）

### 第三段：WebSocket → Web UI 前端

**文件**: `webui/src/api/websocket.ts`

1. `wsManager.connect(sessionId)` (L28) 创建 WebSocket 连接
   - URL: `ws://127.0.0.1:33057/ws/<sessionId>`
   - 自动重连（指数退避，最大 30 秒）
   - 每 30 秒发送 ping 保持连接

2. `wsManager.onMessage(sessionId, handler)` (L28) 注册消息处理器
   - `ws.onmessage` → `JSON.parse` → 遍历 handlers

### 第四段：Web UI 前端 → Zustand store

**文件**: `webui/src/stores/chatStore.ts`

1. `chatStore.connectToSession(sessionId)` (L900)
   - 创建 session 状态，调用 `wsManager.connect(sessionId)`
   - 注册 `wsManager.onMessage(sessionId, msg => handleServerMessage(sessionId, msg))` (L930-934)

2. `chatStore.handleServerMessage()` (L1489) 根据消息类型更新 Zustand store 中的 UI 状态
   - `content_start.text` → `chatState = 'streaming'`
   - `content_delta.text` → 追加到 `streamingText`（带 50ms 节流防抖）
   - `thinking` → 追加 thinking 消息
   - `tool_use_complete` → upsert tool_use 消息 + 清除 pending
   - `tool_result` → 追加 tool_result 消息
   - `status: idle` → 结束当前回合
   - `message_complete` → 设置 tokenUsage + 重置状态
   - `error` → 追加错误消息
   - `permission_request` → 设置 pendingPermission（阻塞用户输入）
   - `session_title_updated` → 更新 sessionStore 中的标题

### 第五段：历史消息加载（非实时）

**文件**: `webui/src/stores/chatStore.ts`, L1173-1262

1. `chatStore.loadHistory(sessionId)` 在 `connectToSession()` 中自动调用
2. 通过 `sessionsApi.getMessages(sessionId)` → HTTP GET `/api/sessions/:id/messages`
3. 服务器端 `sessionService.getSessionMessages()` 读取 JSONL transcript 文件
4. 前端映射为 UIMessage 数组并合并到 live messages 中

### 第六段：Session 列表

**文件**: `webui/src/stores/sessionStore.ts`

1. `sessionStore.fetchSessions()` → `sessionsApi.list()` → HTTP GET `/api/sessions`
2. 服务器端 `sessionService.listSessions()` 扫描 `~/.claude/projects/` 下的 JSONL 文件
3. 返回 `{ sessions: SessionListItem[], total: number }`

## Vite 代理与环境变量

**Vite 配置** (`webui/vite.config.ts`): **不设代理**。开发模式没有 proxy middleware。

**API 基地址** (`webui/src/api/client.ts`):
```
DEFAULT_BASE_URL = ENV_BASE_URL || 'http://127.0.0.1:33055'
ENV_BASE_URL = import.meta.env.VITE_DESKTOP_SERVER_URL
```

- 默认 33055 是**容器模式端口**
- 开发时通过 `.env.development` 设置 `VITE_DESKTOP_SERVER_URL=http://127.0.0.1:33057`
- `client.ts` 中的 `api.get/post` 等方法直接向 `baseUrl + path` 发 `fetch()` 请求

**WebSocket URL** (`webui/src/api/websocket.ts`):
- `buildSessionWebSocketUrl(sessionId)` 从 `getBaseUrl()` 获取 host，然后将协议切换为 `ws:`
- URL 形如：`ws://127.0.0.1:33057/ws/<sessionId>`
- 若存在 authToken，以 query param 方式附加：`?token=xxx`

## CORS

**文件**: `src/server/middleware/cors.ts`

- 开发模式下前端在 `127.0.0.1:33056`，后端在 `127.0.0.1:33057`
- `resolveCors()` 检查 origin 是否为 localhost/127.0.0.1/::1，是则允许
- WebSocket 升级时在 `server/index.ts` 中也做相同 CORS 检查

## 消息类型汇总

### Client → Server (WebSocket)
| 类型 | 用途 |
|------|------|
| `user_message` | 用户发送消息（携带 content 和 attachments） |
| `permission_response` | 用户对工具权限请求的响应 |
| `computer_use_permission_response` | Computer Use 权限响应 |
| `set_permission_mode` | 修改权限模式 |
| `set_runtime_config` | 切换 provider/model |
| `stop_generation` | 停止生成 |
| `prewarm_session` | 预热 session（提前启动 CLI） |
| `ping` | 心跳 |

### Server → Client (WebSocket)
| 类型 | 用途 |
|------|------|
| `connected` | WebSocket 连接成功 |
| `content_start` | 内容块开始（text/tool_use） |
| `content_delta` | 流式内容片段（text/toolInput） |
| `tool_use_complete` | 工具调用完成 |
| `tool_result` | 工具执行结果 |
| `thinking` | 模型思考内容流式输出 |
| `permission_request` | 工具执行权限请求 |
| `message_complete` | 消息回合完成（携带 token 用量） |
| `status` | 状态更新（idle/thinking/compacting/tool_executing） |
| `permission_mode_changed` | CLI 侧权限模式变更广播 |
| `error` | 错误消息 |
| `system_notification` | 系统通知（init/slash_commands/session_cleared/compact_boundary 等） |
| `session_title_updated` | 会话标题更新 |
| `api_retry` | API 重试状态 |
| `streaming_fallback` | 降级到非流式模式 |
| `pong` | 心跳响应 |

## 关键文件索引

| 文件 | 路径 | 职责 |
|------|------|------|
| Server 入口 | `src/server/index.ts` | Bun.serve, CORS, WebSocket upgrade, API 路由 |
| API 路由 | `src/server/router.ts` | REST 请求分发 |
| Session API | `src/server/api/sessions.ts` | 会话 CRUD, inspection, messages |
| Conversation API | `src/server/api/conversations.ts` | 对话状态管理（idle/thinking/compacting/tool_executing） |
| WebSocket Handler | `src/server/ws/handler.ts` | **核心** — CLI↔前端协议翻译, 会话管理 |
| WebSocket Events | `src/server/ws/events.ts` | ServerMessage/ClientMessage 类型定义 |
| ConversationService | `src/server/services/conversationService.ts` | CLI 子进程生命周期管理, SDK 消息路由 |
| CORS | `src/server/middleware/cors.ts` | 跨域策略 |
| Web UI Client | `webui/src/api/client.ts` | HTTP fetch 封装, 基地址解析 |
| Web UI WS | `webui/src/api/websocket.ts` | WebSocket 连接管理, 重连逻辑 |
| Web UI Sessions API | `webui/src/api/sessions.ts` | 会话 REST API 封装 |
| Web UI Chat Store | `webui/src/stores/chatStore.ts` | **核心** — 消息状态管理, ServerMessage 处理 |
| Web UI Session Store | `webui/src/stores/sessionStore.ts` | 会话列表状态管理 |
| Vite 配置 | `webui/vite.config.ts` | 端口 33056, 无 proxy |

## 数据流简洁总结

```mermaid
flowchart LR
    Browser["浏览器
Web UI 33056"]
    BunServer["Bun Server
REST:33057 / WS:33057"]
    CLI["CLI 子进程
Bun.spawn"]
    MainLoop["main loop
agent loop"]
    JSONL["JSONL 文件
~/.claude/projects/"]

    Browser -- "fetch / WS ws://localhost:33057/ws/{id}" --> BunServer
    BunServer -- "SDK WS ws://localhost:33057/sdk/{id}" --> CLI
    CLI -- "Bun.spawn stdout
stream-json" --> MainLoop
    MainLoop --> MainLoop

    Browser -- "HTTP GET
/api/sessions/:id/messages" --> BunServer
    BunServer -- 读取 --> JSONL
    JSONL -.-> MainLoop
```

- **实时流**：CLI stdout 以 stream-json 格式输出 → SDK WebSocket 传回 server → outputCallbacks → translateCliMessage → 浏览器 WebSocket
- **历史加载**：首次连接时通过 REST API `/api/sessions/:id/messages` 读取 JSONL 文件，填充消息历史
- **WebSocket 连接**：`ws://127.0.0.1:33057/ws/<sessionId>`，按 session 维度隔离
- **无 Vite proxy**：开发模式下前端直接请求后端 33057 端口，没有经过 Vite dev server 代理
