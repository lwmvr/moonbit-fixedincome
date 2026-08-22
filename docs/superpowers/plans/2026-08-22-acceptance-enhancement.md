# Acceptance Enhancement Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task with verification checkpoints.

**Goal:** Extend the existing MoonBit fixed-income library with real market conventions, cash-flow validation, instruments, risk analytics, scenarios, benchmarks, documentation, and CI while preserving the proposal file unchanged.

**Architecture:** Keep the existing dependency direction `types → calendar → cashflow → instrument → pricing → scenario`, with `curve` consumed by pricing and scenario. Add focused files per capability, public APIs backed by executable tests, and a small CLI/benchmark layer that consumes the same public APIs as users.

**Tech Stack:** MoonBit stable toolchain, MoonBit standard library, GitHub Actions, PowerShell benchmark/report scripts, Apache-2.0.

## Global Constraints

- Do not modify `docs/osc2026-application.md`.
- Do not add GitLink changes; GitHub is the only remote delivery target for this round.
- Count only real, compiled `.mbt` implementation and test lines; exclude `_build`, generated interfaces, Markdown, and duplicated filler.
- For every behavior change: write a failing MoonBit test, run it, implement the smallest behavior, rerun the focused test, then run the affected package.
- Preserve stable package namespace `lwmvr/moonbit-fixedincome` and public Apache-2.0 licensing.
- Never commit MoonCakes or GitHub credentials.

### Task 1: Toolchain and package inventory

**Files:**
- Modify: `task_plan.md`, `findings.md`, `progress.md`
- Create: `scripts/count-moonbit-lines.ps1`
- Test: command-level checks only

**Interfaces:**
- Produces a repeatable line-count report that excludes `_build`, `*.mbti`, and generated directories and distinguishes implementation from tests.

- [ ] **Step 1: Add the counting script.** Make it enumerate `src` and `cmd` `.mbt` files, count nonblank/non-comment lines, and print totals plus per-package totals.
- [ ] **Step 2: Run it against the baseline.** Record the measured baseline in `findings.md`; do not copy the申报书 number.
- [ ] **Step 3: Run `moon version --all`, `moon check --target all --deny-warn`, and `moon test --target all --deny-warn`.** Record exact outputs and any stable-toolchain incompatibility.
- [ ] **Step 4: Commit.** `git add scripts/count-moonbit-lines.ps1 task_plan.md findings.md progress.md; git commit -m "chore: add reproducible MoonBit source accounting"`.

### Task 2: Market conventions and validated cash-flow primitives

**Files:**
- Create: `src/types/convention.mbt`, `src/types/validation.mbt`
- Create: `src/types/convention_test.mbt`, `src/types/validation_test.mbt`
- Modify: `src/types/moon.pkg`, `src/types/error.mbt`, `src/cashflow/cash_flow.mbt`
- Test: `src/types/*_test.mbt`, `src/cashflow/cashflow_test.mbt`

**Interfaces:**
- Produces `Compounding` with simple, periodic, and continuous conversion helpers; `CashFlowValidation` with date ordering, finite amount, and kind-total checks; `CashFlowBook` with stable sorting and totals.
- Consumes `Date`, `Rate`, `CashFlow`, `CashFlowKind`, and `DomainError`.

- [ ] **Step 1: Add failing tests** for zero/negative/large rates, continuous-to-periodic conversion, empty books, duplicate dates, non-finite amounts, and principal/interest totals.
- [ ] **Step 2: Run `moon test src/types --deny-warn` and `moon test src/cashflow --deny-warn`;** confirm failures come from missing symbols or missing behavior.
- [ ] **Step 3: Implement the convention and validation types** with explicit `Result` errors; never silently sort or repair invalid input in validation.
- [ ] **Step 4: Rerun focused tests, then `moon check --target all --deny-warn`.**
- [ ] **Step 5: Commit** `feat: add validated market conventions and cash-flow books`.

### Task 3: Schedules, floating resets, amortization, and payment events

**Files:**
- Create: `src/calendar/holiday_set.mbt`, `src/calendar/holiday_set_test.mbt`
- Create: `src/cashflow/floating_reset.mbt`, `src/cashflow/prepayment_rules.mbt`, `src/cashflow/payment_events.mbt`
- Create: `src/cashflow/floating_reset_test.mbt`, `src/cashflow/prepayment_rules_test.mbt`, `src/cashflow/payment_events_test.mbt`
- Modify: `src/calendar/moon.pkg`, `src/cashflow/moon.pkg`, `src/cashflow/amortization.mbt`, `src/calendar/schedule.mbt`

**Interfaces:**
- Produces `ResetObservation`, `FloatingRateRule`, `PrepaymentRule`, `PaymentEvent`, and deterministic event expansion into `CashFlow` arrays.
- Consumes `Date`, `SchedulePeriod`, `DayCount`, `BusinessDayConvention`, `CashFlow`, and `LoanPayment`.

- [ ] **Step 1: Write failing tests** for fixing dates, publication lags, floors/caps, holiday adjustment, partial/full prepayment, zero-rate amortization, and final balance reconciliation.
- [ ] **Step 2: Run focused package tests and confirm red.**
- [ ] **Step 3: Implement reset, prepayment, and event expansion APIs** with explicit boundary errors and deterministic date ordering.
- [ ] **Step 4: Run focused tests plus all calendar/cashflow tests.**
- [ ] **Step 5: Commit** `feat: expand schedules and floating cash-flow events`.

### Task 4: Instrument lifecycle and exercise selection

**Files:**
- Create: `src/instrument/lifecycle.mbt`, `src/instrument/callable_schedule.mbt`, `src/instrument/floating_rate_note.mbt`
- Create: `src/instrument/lifecycle_test.mbt`, `src/instrument/callable_schedule_test.mbt`, `src/instrument/floating_rate_note_test.mbt`
- Modify: `src/instrument/moon.pkg`, `src/instrument/extensions.mbt`

**Interfaces:**
- Produces `InstrumentCashFlows`, `ExerciseEvent`, `ExerciseSchedule`, `FloatingRateNote`, and a deterministic `select_exercise` function for supplied exercise decisions.
- Consumes the cash-flow/event APIs from Tasks 2–3 and `DiscountCurve` only through pricing-facing inputs; it must not perform valuation internally.

- [ ] **Step 1: Add failing tests** for issue date, settlement date, maturity, callable/callable-not-exercised branches, put events, floating coupons, and invalid exercise ordering.
- [ ] **Step 2: Verify red with `moon test src/instrument --deny-warn`.**
- [ ] **Step 3: Implement lifecycle and instrument projections** using existing bond/note conventions and no live market dependencies.
- [ ] **Step 4: Run instrument tests and all-target check.**
- [ ] **Step 5: Commit** `feat: add instrument lifecycle and floating rate notes`.

### Task 5: Curve construction and advanced valuation/risk

**Files:**
- Create: `src/curve/quote.mbt`, `src/curve/curve_validation.mbt`, `src/curve/key_rate_curve.mbt`
- Create: `src/curve/quote_test.mbt`, `src/curve/curve_validation_test.mbt`, `src/curve/key_rate_curve_test.mbt`
- Create: `src/pricing/risk_attribution.mbt`, `src/pricing/cashflow_matching.mbt`, `src/pricing/advanced_metrics.mbt`
- Create: `src/pricing/risk_attribution_test.mbt`, `src/pricing/cashflow_matching_test.mbt`, `src/pricing/advanced_metrics_test.mbt`
- Modify: `src/curve/moon.pkg`, `src/pricing/moon.pkg`, `src/pricing/present_value.mbt`, `src/pricing/risk_metrics.mbt`

**Interfaces:**
- Produces quote conversion, node validation, key-rate shift, DV01, key-rate duration, carry/roll-down, price/yield attribution, and cash-flow matching results.
- Consumes `DiscountCurve`, `CashFlowBook`, `PresentValueResult`, `YieldResult`, and `Tolerance`.

- [ ] **Step 1: Write failing tests** with hand-computable flat-curve and two-node cases, including non-monotonic nodes, zero horizon, negative rates, and no-match cash-flow targets.
- [ ] **Step 2: Run curve and pricing focused tests and observe red.**
- [ ] **Step 3: Implement quote/curve validation and analytic/finite-difference risk APIs.**
- [ ] **Step 4: Verify monotonicity, conservation, and tolerance behavior with focused tests, then all targets.**
- [ ] **Step 5: Commit** `feat: add curve validation and key-rate risk analytics`.

### Task 6: Portfolio, scenarios, tree analytics, and report objects

**Files:**
- Create: `src/scenario/tree.mbt`, `src/scenario/portfolio_attribution.mbt`, `src/scenario/report.mbt`
- Create: `src/scenario/tree_test.mbt`, `src/scenario/portfolio_attribution_test.mbt`, `src/scenario/report_test.mbt`
- Modify: `src/scenario/moon.pkg`, `src/scenario/portfolio.mbt`, `src/scenario/stress_matrix.mbt`

**Interfaces:**
- Produces probability-tree traversal with probability-sum checks, portfolio contribution reports, and serializable deterministic stress rows.
- Consumes public instrument cash flows, pricing metrics, key-rate shifts, and `ScenarioResult`.

- [ ] **Step 1: Add failing tests** for probability conservation, empty trees, duplicate scenario names, zero/negative weights, portfolio totals, and stress ordering.
- [ ] **Step 2: Run `moon test src/scenario --deny-warn` and confirm red.**
- [ ] **Step 3: Implement tree, attribution, and report APIs** with stable ordering and explicit errors.
- [ ] **Step 4: Run scenario tests, then all package tests.**
- [ ] **Step 5: Commit** `feat: add portfolio attribution and scenario reports`.

### Task 7: Real benchmark fixture, CLI, and boundary corpus

**Files:**
- Create: `benchmarks/treasury_curve_sample.csv`, `benchmarks/portfolio_sample.csv`, `benchmarks/README.md`
- Create: `scripts/run-benchmark.ps1`, `scripts/run-boundary-check.ps1`
- Create: `cmd/benchmark/main.mbt`, `cmd/benchmark/moon.pkg`
- Create: `cmd/benchmark/benchmark_test.mbt`
- Modify: `.gitignore`, root `moon.pkg`

**Interfaces:**
- Produces a deterministic CLI benchmark over the public curve/portfolio fixtures and a boundary-check command that invokes all target tests.
- Consumes only project APIs; fixture provenance and units are documented in `benchmarks/README.md`.

- [ ] **Step 1: Add failing benchmark smoke tests** for fixture parsing/validation and expected portfolio counts.
- [ ] **Step 2: Implement fixture loading and benchmark aggregation** without embedding fabricated timings.
- [ ] **Step 3: Run the benchmark script and record actual output** in `benchmarks/results.md` with `moon version --all`, command, date, OS, input counts, elapsed time, and result checksum.
- [ ] **Step 4: Run boundary checks and confirm deterministic output.**
- [ ] **Step 5: Commit** `test: add reproducible benchmark and boundary corpus`.

### Task 8: README, CI, release metadata, and final self-review

**Files:**
- Modify: `README.md`, `README.mbt.md`, `CHANGELOG.md`, `.github/workflows/check.yml`, `.github/workflows/publish.yml`
- Create: `docs/benchmarking.md`, `docs/self-review-2026-08.md`
- Modify: `task_plan.md`, `findings.md`, `progress.md`

**Interfaces:**
- Produces a public project homepage, stable development commands, CI quality gates, a manual publish workflow, and evidence-based self-review.

- [ ] **Step 1: Replace README.md** with project-oriented sections and remove internal acceptance wording; verify no `申报人|结项|唯一贡献者|申报书` appears in public README files.
- [ ] **Step 2: Update CI** to install current stable MoonBit, use the actual default branch `main`, run check/test/fmt/info/generated diff/CLI smoke test on the matrix, and keep publish credentials only in GitHub Secrets.
- [ ] **Step 3: Run local equivalent commands** including `moon fmt --check`, `moon info`, generated diff check, all-target check/test, CLI run, and benchmark smoke test.
- [ ] **Step 4: Run the source counter and `git diff --check`;** verify the申报书 has no diff and the effective source total is reported honestly.
- [ ] **Step 5: Inspect `git remote show origin`, GitHub Actions, package namespace, license, history, and MoonCakes status; write `docs/self-review-2026-08.md` with facts, unknowns, and blockers.
- [ ] **Step 6: Commit** `docs: finalize acceptance documentation and CI`.

## Self-review

- The plan covers every design section: domain expansion (Tasks 2–6), tests (Tasks 2–7), benchmark evidence (Task 7), README and CI (Task 8), and delivery review (Task 8).
- No task depends on a generated interface or changes the proposal file.
- All public names used by later tasks are defined in the producing task; implementation signatures are to be confirmed against the installed MoonBit compiler before coding, with focused red tests catching mismatches.
- There are no `TODO`, `TBD`, or vague “handle appropriately” steps.
