# OSC 2026 黑客松交付自检

最后核查日期：2026-08-09

| 检查项 | 当前状态 | 证据或后续动作 |
| --- | --- | --- |
| MoonBit 为主要实现语言 | 已满足 | 核心实现位于 `src/`，CLI 位于 `cmd/` |
| 选题避免成熟生态重复 | 已核查 | 关键词检索 `finance`、`bond`、`cashflow`、`yield`、`curve`、`loan`、`calendar`、`daycount`，未发现固定收益定价成熟重合项目 |
| 项目范围可扩展 | 已满足 | 类型、日历、现金流、工具、曲线、定价、情景分层；扩展接口单独记录 |
| README 与可运行示例 | 已满足 | 根目录 README 链接到 `README.mbt.md`，`moon run cmd/fixedincome` 提供端到端示例 |
| 测试与构建 | 已满足 | `moon check --deny-warn`、`moon test --deny-warn` |
| 格式化与信息生成 | 已满足 | `moon fmt --check`、`moon info` 后检查生成文件无差异 |
| CI | 已满足 | 使用 MoonBit 社区 workflow 模板的跨平台检查和手动发布流程 |
| OSI 许可证与来源说明 | 已满足 | `LICENSE`、`NOTICE`、`docs/formula-notes.md` |
| 可追溯提交历史 | 已满足 | 每个阶段独立提交，最终提交数需大于 10 |
| 单一真实贡献者 | 已满足 | 本地与远程均为 `lwmvr`，无 `Co-authored-by`；GitLink 统计唯一作者 100% |
| GitHub 与 GitLink 公开仓库 | 已满足 | GitHub `lwmvr/moonbit-fixedincome` 使用 `main`；GitLink 同名仓库使用 `master` |
| MoonCakes | 待外部通道/token | `moon publish --dry-run` 打包、解包和检查通过；发布端点返回 channel closed，已保留手动发布 workflow，不写入凭据 |
| 有效 MoonBit 源码规模 | 已统计 | 2071 行 `.mbt` 源码，排除 `_build` 生成物；扩展层已包含浮动利率、可赎回、现金流树、敏感度和组合聚合 |

## 发布前命令

```text
moon fmt --check
moon info
git diff --exit-code
moon check --deny-warn
moon test --deny-warn
moon run cmd/fixedincome
git diff --check
```

Moon 0.10.4 当前不接受 `--deny-warn` 作为 `moon fmt` 和 `moon info` 的参数，因此 CI 对这两个命令使用等价的生成文件无差异检查；`check` 和 `test` 继续使用严格参数。
