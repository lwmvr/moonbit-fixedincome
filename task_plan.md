# moonbit-fixedincome 项目计划

## 目标

制作并发布一个原创、可扩展的 MoonBit 固定收益现金流定价库，满足 2026 年 8 月 MoonBit 黑客松的仓库、CI、测试、文档、MoonCakes 与提交历史要求。

## 阶段

- [x] 阶段 1：完成赛事官网、MoonCakes、参考 CI 和空仓库勘察
- [x] 阶段 2：完成总体架构与数据模型设计确认
- [x] 阶段 3：写入并自审设计文档、实施计划
- [x] 阶段 4：建立 MoonBit 模块、核心类型、日期日历和日计数
- [x] 阶段 5：实现现金流、债券、票据、贷款与提前偿还
- [x] 阶段 6：实现贴现曲线、定价、收益率、久期、凸性和压力测试
- [x] 阶段 7：补齐 CLI 示例、README、许可证、来源说明、变更记录与仓库自检
- [x] 阶段 8：补齐 CI，运行 moon fmt/check/test/info 的严格检查
- [x] 阶段 9：形成真实的原子提交历史（至少 12 个有效提交，单一作者）
- [x] 阶段 10：使用当前授权分别创建并推送 GitHub 与 GitLink 仓库，核对默认分支和远程结构
- [ ] 阶段 11：发布 MoonCakes 或完成发布前检查，完成 OSC 2026 清单自检

## 全局约束

- 项目标识：`moonbit-fixedincome`
- 项目名称：MoonBit 固定收益现金流定价库
- 主要实现语言：MoonBit
- 首发能力：现金流、应计利息、付息频率、日计数、节假日调整、摊还贷款、提前偿还、固定收益定价、久期、凸性、价格/收益率、抽象贴现曲线、压力测试。
- 扩展边界：浮动利率债券、可赎回债券、现金流树保留接口和最小原型。
- CI 必须覆盖格式化、信息生成、检查、测试；优先验证 `moon fmt --deny-warn` 和 `moon info --deny-warn`，若当前工具链参数语义不同，记录实测结果并采用等价严格检查。
- 远程仓库只保留 GitLink 账号本人作为作者；GitHub 使用当前 `gh auth login` 授权，不使用历史缓存账号；不添加虚拟贡献者。
- 不把密码、令牌或个人凭据写入文件、提交、README、命令参数记录或 CI。

## 错误记录

| 错误 | 尝试 | 处理 |
|---|---:|---|
| Firecrawl CLI 未安装 | 1 | 改用浏览器与官方网页读取，未伪造抓取结果 |
| 参考 GitHub URL 重定向到 `PaiGack/moonbit_sshclient` | 1 | 记录实际可读的工作流内容，并按用户给出的路径意图核对 CI |
| `gh auth status` 读取配置被 Windows 沙箱拒绝 | 1 | 后续使用受控授权命令重试；不改写 GitHub 配置 |
| `moon info --deny-warn` 不支持 | 1 | 使用 `moon info` 并检查生成接口 diff |
| `moon fmt --deny-warn` 不支持 | 1 | 使用 `moon fmt --check`；格式化前用 `moon fmt` 规范化 |
| `moon fmt --check --warn` 互斥 | 1 | 使用 `moon fmt --check`，不伪造组合参数 |

## 当前状态

本地实现、扩展 API、CI、单一作者提交历史和 GitHub/GitLink 发布已完成。MoonCakes dry-run 的打包与解包检查通过，但当前发布请求因环境通道关闭而未完成，未声称已经发布。
