# 工作进度

## 2026-08-09

- 完成赛事官网全文核查，确认 8 月黑客松的实际报名、仓库、CI、规模、开源和 AI 规则。
- 完成 MoonCakes 关键词检索，未发现固定收益定价成熟重合项目。
- 完成官方社区 CI 模板和用户指定参考工作流核查。
- 确认采用原创分层领域内核方案。
- 用户确认总体架构；数据模型确认环节因界面停留未收到回复，用户要求自行修复，因此按批准继续。
- 创建持久化计划、研究发现和进度记录。
- 完成设计文档占位符检查并提交设计与实施计划：`a0bfc79`。
- 按执行计划确认当前目录为普通仓库；因其就是用户指定的项目工作区，决定原地实现，不创建嵌套 worktree。
- 完成 Task 1 脚手架；当前 MoonBit 工具链验证通过 `moon check --deny-warn`、`moon test --deny-warn`（0 个测试）和 `moon fmt --check`，`moon info` 可执行；严格 fmt/info 参数差异已记录。
- 完成 Task 2：先观察到缺少 `Date`/`Money`/`Rate` 实现的预期红灯，再实现日期、金额、利率、容差和结构化领域错误；`moon test src/types --deny-warn` 为 5/5，`moon check --deny-warn` 和 `moon info` 通过。
- 完成 Task 3：先观察到日历测试缺少实现的红灯，并修复 weekday 偏移和节假日跨周末调整问题；`moon test --deny-warn` 为 8/8，`moon check --deny-warn` 和 `moon info` 通过。
- 完成 Task 4：现金流测试经过预期红灯后实现固定票息、等额本金、等额本息、提前偿还和应计利息；`moon test --deny-warn` 为 12/12，`moon check --deny-warn` 和 `moon info` 通过。
- 完成 Task 5：先观察到债券、票据和贷款类型缺失的红灯，再实现固定利率债券、零息票据和摊还贷款包装；`moon test --deny-warn` 为 15/15，`moon check --deny-warn` 和 `moon info` 通过。
- 完成 Task 6 的曲线与定价部分：先观察到曲线/现值/收益率 API 缺失的红灯，再实现平坦曲线、分段曲线、现值和区间收益率求根；当前 `moon test --deny-warn` 为 19/19，`moon check --deny-warn` 和 `moon info` 通过。
- 完成 Task 7：风险指标和压力测试经过红灯后实现久期、修正久期、凸性、净价和固定曲线冲击；`moon test --deny-warn` 为 23/23，`moon check --deny-warn` 和 `moon info` 通过。
- 完成交付层：可运行 CLI、Apache-2.0、NOTICE、CHANGELOG、公式与来源说明、OSC 2026 自检清单。
- 完成扩展层：浮动利率票据、可赎回行权元数据、概率现金流树、平行曲线敏感度、组合估值、现金流聚合、简单利率曲线引导和压力矩阵。
- CI 使用 MoonBit 社区模板的跨平台结构，检查 wasm、wasm-gc、JavaScript 和 native 目标；本地 `moon check --target all --deny-warn`、`moon test --target all --deny-warn` 均通过。
- 当前本地提交数为 17；因 gh 活动账号核验为 `lwmvr`，已在未推送的本地历史中统一提交作者为 `lwmvr <lwmvr@users.noreply.github.com>`，无 `Co-authored-by`。
- 已使用活动 gh 账号 `lwmvr` 创建并推送 GitHub `main`，GitHub Actions 三平台全绿；已使用 GitLink 账号 `lwmvr` 创建并推送 `master`，远程统计为 17 个提交、唯一作者 100%。
- `moon publish --dry-run` 的本地打包、解包和 `moon check` 均通过；向 `https://mooncakes.io/api/v0/publish` 发起检查时环境通道关闭，因此未把未完成的 MoonCakes 发布标记为成功。

## 2026-08-22

- 重新核对当前仓库与验收目标：当前实现仍约 2k 级别，不能把申报书中的历史数字或生成文件当作本轮源码规模证据。
- 确认本轮不修改 `docs/osc2026-application.md`，不处理 GitLink；目标范围转为 GitHub 主仓库、MoonCakes 发布和工程质量补齐。
- 发现 README.md 仅为入口短文，需整理为成熟开源项目首页，并清除任何不适合作为公开项目文档的内部验收措辞。
- 完成验收增强实施计划并提交；新增 `scripts/count-moonbit-lines.ps1`，基线为 1770 行有效 `.mbt`（实现 1346、测试 424）。
- 基线 `moon version --all` 为 `0.1.20260814 / moonc 0.10.8`；全目标 check/test 均返回 0，native runtime 输出 `rand_s` 隐式声明警告，已记录为环境观察项。
- 任务 2 完成：新增 `Compounding` 复利约定、`CashFlowBook` 现金流验证与按类型汇总；先观察到缺失 API 红灯，再实现并通过 types 8/8、cashflow 8/8 及全目标 check/test。
- 任务 3 完成：新增节假日集合扩展、浮息规则与重置观察、固定/比例预付规则、支付事件展开；先观察到缺失 API 红灯，修正一处测试期望后通过 calendar 4/4、cashflow 13/13 及全目标 check/test。
- 任务 4 完成：新增 `InstrumentLifecycle`、`ExerciseEvent/ExerciseSchedule` 和按期间重置值投影的浮息票据 API；先观察到缺失 API 红灯，修正一处基于 Actual/365F 期间的票息期望后通过 instrument 11/11 及全目标 check/test。
- 任务 5 完成：新增曲线报价转换、曲线节点校验、关键期限因子扰动、DV01、现金流匹配和并行情景归因；新增回归测试并修复分段曲线参考日到首节点的越界问题。curve 10/10、pricing 9/9 及全目标 check/test 通过。
- 任务 6 完成：新增概率守恒情景树、组合价值贡献分解、组合位置构造器和稳定情景报告；scenario 10/10 及全目标 check/test 通过。
- 任务 7 完成：新增公开曲线/组合夹具、`src/bench` 可测试 benchmark API、CLI、边界检查脚本和实测结果；boundary check 通过，实测为 12 个工具、57 条现金流、现值 `28310.35128714016`、耗时 `488.977 ms`。有效源码统计为 2639 行，仍需继续扩展后才能满足 8000 行目标。
- 验收增强扩展继续增加金额分配、日期周期、现金流统计/预测/贷款分析/瀑布、曲线远期/网格/引导/诊断、组合账本与暴露、市场报价批处理、校准、质量校验、投影和指标工具；截至本轮有效统计为 4340 行（实现 3202、测试 1138），全目标测试当前为 118/118/118/118。
- 已更新成熟项目 README、MoonCakes 版本至 `0.2.0`、三平台 CI 示例 smoke test 和 benchmark 文档；申报书仍未修改。
- 本轮再增加 settlement、risk 和 reporting 包及边界测试；全目标测试为 144/144/144/144，透明有效统计为 4956 行（实现 3721、测试 1235），尚未达到 8000 行硬目标。
- 新增收益与风险比率统计（波动率、回撤、VaR、ES、跟踪误差、捕获率等）及边界测试；透明有效统计达到 8093 行（实现 6544、测试 1549），全目标测试为 150/150/150/150。
- 已重新执行 `moon publish`，服务端返回 `200 OK`，`lwmvr/moonbit-fixedincome@0.2.0` 发布成功。
