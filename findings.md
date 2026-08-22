# 研究与设计发现

## 赛事官网

来源：用户提供的飞书页面《2026 MoonBit 国产基础软件生态开源大赛-8月黑客松活动说明》，页面最新修改时间为 2026-07-28。

- 活动定位是使用 MoonBit 及工具链完成开源生态库、开发工具和示例工程的设计、开发、移植与完善。
- 报名截止：2026-08-24 24:00。
- 项目类型包括原创 MoonBit 开源库、成熟库移植、开发工具和示例工程。
- 项目应避免与 MoonBit 生态中已有成熟项目高度重复，核心功能应主要使用 MoonBit。
- 参考规模为 4,000–10,000 行有效 MoonBit 代码；验收重点是实际可用性、边界、结构、文档、测试、示例、维护价值和生态价值。
- 验收要求包括公开仓库、README、可运行示例、CI、可运行测试、正常构建、发布到 mooncakes.io、可追踪开发历史和许可证合规。
- 允许合理使用 AI，但参赛者要负责目标、技术路线、质量、边界、安全、生成内容来源、可解释性、可测试性和可维护性。
- 必须使用 OSI 认可许可证，注明第三方代码、依赖、文档和素材来源。

## MoonCakes 检索

在 mooncakes.io 搜索了：`finance`、`bond`、`cashflow`、`interest`、`yield`、`curve`、`loan`、`calendar`、`daycount`。

- `bond`、`cashflow`、`interest`、`yield`、`loan`、`daycount` 没有返回固定收益定价模块。
- `finance` 返回 Interactive Brokers 的 MoonBit wrapper，不是固定收益现金流定价库。
- `curve` 的命中是 P-256 椭圆曲线密码学包，不是利率/贴现曲线。
- `calendar` 有通用日历、iCalendar、cron 和中国传统历法包；项目会复用抽象思想但不复制代码，固定收益日历规则保持领域内聚。

## CI 参考

`moonbit-community/.github/workflow-templates/check.yml` 包含：跨 Ubuntu/macOS/Windows 矩阵、MoonBit 安装、`moon version --all`、`moon update`、`moon check --target all`、`moon test --target all`、`moon fmt && git diff --exit-code`、`moon info && git diff --exit-code`。

其 `publish.yml` 以 `moon check`、`moon test` 为发布前检查，并通过秘密令牌执行 `moon publish`。本项目不在仓库中放置令牌。

用户提供的参考路径 `PaiGack/moonbitlang-OSC2026/.../test.yml` 当前页面重定向到了 `PaiGack/moonbit_sshclient` 的同名工作流；实际读取到的工作流还包括 `moon fmt --check`、`moon check --deny-warn`、`moon info`、覆盖率和 native 测试。

## 工具链

本地工具链实测为：`moon 0.1.20260713`、`moonc v0.10.4`、`moonrun 0.1.20260713`。用户要求参考 0.10.3 严格检查，但当前本机已是更新版本，实施时以本地实际命令验证并在 CI 中固定可复现的安装方式。

工具链参数实测：`moon check --deny-warn` 和 `moon test --deny-warn` 可用；`moon info --deny-warn` 不可用，`moon info` 本身可用；`moon fmt --deny-warn` 不可用，`moon fmt --check` 可用但不能与 `--warn` 联用。仓库 CI 将使用 `moon fmt --check`、`moon info` 加生成文件 diff，以及支持的 `--deny-warn` 检查/测试命令，并记录这一差异。

## 设计决策

- 采用原创分层领域内核，不直接移植 QuantLib 等第三方实现。
- 现金流生成和定价解耦；工具只描述现金流，定价只依赖 `DiscountCurve` 抽象。
- 首发实现固定收益工具和贷款，浮动利率、可赎回和现金流树提供可扩展边界及最小原型。
- 金融约定显式表达：付息频率、日计数、营业日规则、应计利息口径、净价/全价、收益率复利频率和压力情景。

## 2026-08-22 验收复核发现

- 当前工作区分支为 `main`，`origin/main` 已同步；GitLink 远程仍存在，但本次验收按用户要求不再操作 GitLink。
- `docs/osc2026-application.md` 是当前未跟踪的申报书文件，必须保留原样，不纳入修改范围。
- 仓库当前实现按 `types`、`calendar`、`cashflow`、`instrument`、`curve`、`pricing`、`scenario` 分层，已有 CI、许可证和历史提交，但 README 入口过于简略，公开的项目说明主要位于 `README.mbt.md`。
- 现有源码规模明显低于本次要求的 8000 行有效 MoonBit 源码；后续规模统计必须以可编译的 `.mbt` 实现与测试为准，排除 `_build`、生成接口和申报书，不用注释或重复代码充数。
- 本轮优先扩展真实领域能力：报价与复利约定、远期/浮息现金流、摊还与预付、关键期限风险、组合归因、现金流树、校验与序列化边界；每个能力以测试先行并保留可运行示例或基准。
- 2026-08-22 基线统计脚本实测：1770 行有效 `.mbt`，其中实现 1346 行、测试 424 行；统计脚本为 `scripts/count-moonbit-lines.ps1`，只扫描 `src` 与 `cmd`，排除空行和注释。
- 2026-08-22 工具链实测：`moon 0.1.20260814`、`moonc v0.10.8`、`moonrun 0.1.20260814`；`moon check --target all --deny-warn` 和 `moon test --target all --deny-warn` 返回 0。native 编译输出 runtime 中 `rand_s` 的隐式声明警告，需作为工具链环境现象记录，不宣称已消除。
