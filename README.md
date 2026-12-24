## HTTP workflow for Calcit

based on [calcit-http](https://github.com/calcit-lang/calcit-http).

在 <a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/http-workflow" target="_blank" rel="noopener noreferrer">Calcit Viewer</a> 中在线浏览 `calcit.cirru` 源码（基于本模板创建新仓库时，请将 `?repo=<owner>/<repo>` 替换为自己的仓库）。

使用者注意：当前源码配对 Calcit **0.66.0**、HTTP **0.4.21** 和
Stir Template **0.2.20**。更新依赖后，请为目标架构重新构建原生动态库。

路由通过 HTTP 的具名 `Request` 读取路径和请求体。无请求体时，
`/post-json` 仍返回 `"sent-data": null`，未知路由仍回显原始请求。
HTTP 的配置参数现在用 `Option :some` 包装，示例沿用原端口和路由。
此项目仅为 native HTTP 开发示例，不部署或重启任何服务。

示例默认监听配置保持不变，不能当作已认证的生产接口；本地试用应显式绑定回环，
不要提交真实敏感内容。请求日志只输出方法和路径，不输出查询字符串、请求体或解析后的 POST 内容；路径本身仍可能包含用户数据。

### Usages

```bash
caps --strict --ci
caps verify --toolchain
calcit calcit.cirru --entry server
```

`on-request` 只接收具名 `Request`，已知路由返回 `Some (Map Tag ResponseValue)`。未知路由由服务器入口直接回显原始请求。
`ResponseValue = Tag | Number | String | Map<Tag,String>` 覆盖当前状态、状态码、正文和 headers；
它约束值域，不表达按键区分的完整响应结构。四处重复的成功响应统一使用 `ok-response`，
该构造函数固定原状态与 200 状态码，并要求 Content-Type 和正文均为 String。
不把 HTTP wire Map 改为 Struct，不改变路由或监听配置。未来添加其他响应值时须先明确类型合同。
原生 HTTP 请求保留受检的开放边界；POST JSON 使用封闭 `JsonValue`，false、0、null 和嵌套结构继续原样返回。JSON 的格式化细节和服务日志中的值表示可能变化。
无效 JSON 返回 HTTP 400 和通用错误信息，服务继续处理后续请求；空 body 仍按 null 处理。
Caps strict、toolchain、全定义检查及完整 strict 已通过；隔离负例确认 Bool 正文/Bool header 被拒绝，
构造函数也拒绝 Number 正文/Content-Type。每个负例单独检查，不将混合诊断中的 passed 行当作独立证明。
原 JSON/HTML/POST smoke 在隔离回环进程中通过，并验证了 Unicode、false、0、null、数组和默认路由。
HTML 示例使用 Stir 的递归 `TypedHtmlElement` 约束外层与标题的属性和子节点，转换为旧格式后交给 `make-page`；页面结构、文本和样式保持不变。
Read `calcit docs agents --contract`
before modifying the Snapshot, and use `calcit tree` / `calcit edit` for changes.
Both entries use the native target and the same HTTP request handler.

JSON parsing and pretty-printing use Calcit built-ins; the archived native
`calcit-json` module is no longer needed. Requests retain their heterogeneous
`Map<Tag,Dynamic>` boundary. The handler's self-owned response values use the
closed `ResponseValue` union while keeping the ordinary Map wire format.
Path and body values are decoded as `Option<String>` before use. POST JSON is
parsed into closed `JsonValue` and echoed with the same JSON values; the
formatting and debug representation may differ.

CI retains the existing localhost JSON, HTML, and POST smoke test. This native
server example has no frontend artifact and needs no COS upload configuration.

JSON/HTML/POST 路由、页面结构和服务监听配置保持。保留原 CI 和类型门禁，
PR 另用现有 `program-diff --fail-on-widening` 拒绝返回槽退回 Dynamic 等 schema 放宽；
不增加检查脚本、强转或质量预算。测试副本仅覆盖监听地址及端口，验收后已停止。

历史上从正式 tag `0.0.10` 升级到 `0.0.13` 时，包含以下迁移：
退役 `calcit-json` 改用 core `json-parse` / `json-pretty`，path/body 读取检查为
`Option<String>`，handler 的输入输出从整体 Dynamic 收窄为 `Map<Tag,Dynamic>`，
并使用当前 match / Option 方法。两入口继续 native，回退时应成套还原工具链和依赖。

strict 仍如实记录原始请求的开放边界和缺失 POST body 对应的 nil；
响应输出的 Dynamic 由实际可证明的 union 替代，不以强转隐藏边界。本地验收不代表所有平台的运行支持。

### Workflow

https://github.com/calcit-lang/http-workflow

### License

MIT
