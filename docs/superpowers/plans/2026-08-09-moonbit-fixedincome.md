# MoonBit Fixed Income Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and publish an original, testable MoonBit fixed-income cash-flow pricing library with bond, note, loan, discount-curve, analytics, scenario, documentation, CI, and release hygiene suitable for the August 2026 MoonBit hackathon.

**Architecture:** Use a one-module, one-way package graph: `types` → `calendar`, `cashflow`, `curve` → `instrument` → `pricing` → `scenario` and examples. Instruments only generate cash flows; pricing consumes cash flows and a `DiscountCurve` abstraction. CLI/examples call public APIs and contain no pricing logic.

**Tech Stack:** MoonBit toolchain 0.10.4 locally (compatible with the event’s 0.10.3 guidance), Moon package manager, MoonBit black-box tests, GitHub Actions, MoonCakes, Apache-2.0.

## Global Constraints

- Project identifier is `moonbit-fixedincome`; project name is `MoonBit 固定收益现金流定价库`.
- The implementation is original MoonBit code; do not copy third-party implementation code.
- Initial scope includes cash flows, accrued interest, frequencies, day-count rules, holiday adjustment, amortizing loans, prepayment, fixed-income pricing, duration, convexity, price/yield conversion, abstract discount curves, and stress tests.
- Floating-rate instruments, callable instruments, and cash-flow trees must have explicit extension boundaries and minimum runnable prototypes, without destabilizing the fixed-rate core.
- CI and local verification must attempt `moon fmt --deny-warn`, `moon info --deny-warn`, `moon check --deny-warn`, and `moon test --deny-warn`; record the exact supported equivalent if the installed CLI rejects a flag.
- Do not place credentials, tokens, passwords, or private URLs in source, commits, README, CI, or generated metadata.
- Every commit must use the authenticated repository owner’s identity only; do not add `Co-authored-by`, bot authors, or invented contributors.
- Remote default branch must be `main`; GitHub must use the current `gh auth login` identity; GitLink must use the user-provided account without exposing its password.

---

### Task 1: Create the MoonBit module and package skeleton

**Files:**
- Create: `moon.mod.json` or the current toolchain’s canonical `moon.mod` format, after checking `moon new` output.
- Create: `moon.pkg.json` or the current toolchain’s canonical `moon.pkg` format for each package.
- Create: `src/types/`, `src/calendar/`, `src/cashflow/`, `src/curve/`, `src/instrument/`, `src/pricing/`, `src/scenario/`, `cmd/fixedincome/`.
- Create: `.gitignore`.

**Interfaces:**
- Produces an empty but checkable package graph with no cyclic imports.

- [ ] **Step 1: Inspect current module syntax and templates**

Run `moon new --help`, `moon version --all`, and `moon ide outline` in a temporary scratch directory outside the repository. Use the syntax emitted by the installed toolchain rather than guessing legacy JSON fields.

- [ ] **Step 2: Create the module and package manifests**

Set the module name to `moonbit-fixedincome`, keep the library packages dependency-free, and mark only `cmd/fixedincome` as an executable package.

- [ ] **Step 3: Add the ignore rules**

Ignore `.moon/`, generated `target/`, local credentials, `.firecrawl/`, editor files, and OS metadata; do not ignore source, tests, docs, or workflows.

- [ ] **Step 4: Run the empty graph checks**

Run `moon check --deny-warn` and `moon info --deny-warn`. Expected result: exit code 0 with no generated diff.

- [ ] **Step 5: Commit**

Commit as `chore: scaffold fixed income MoonBit module`.

### Task 2: Implement domain primitives and structured errors

**Files:**
- Create: `src/types/date.mbt`.
- Create: `src/types/money.mbt`.
- Create: `src/types/rate.mbt`.
- Create: `src/types/error.mbt`.
- Create: `src/types/types_test.mbt`.

**Interfaces:**
- `Date` validates year/month/day and exposes comparison and day arithmetic.
- `Money` preserves currency and minor-unit precision.
- `Rate` and numerical tolerance are shared by pricing packages.
- Public constructors return structured errors for invalid input.

- [ ] **Step 1: Discover stable numeric, string, array, and result APIs**

Use `moon ide doc` for the installed core APIs before writing signatures. Record any changed API names in `findings.md`.

- [ ] **Step 2: Write failing tests**

Cover leap-day construction, invalid month/day rejection, date ordering, money currency mismatch, and invalid rate input. Run `moon test src/types --deny-warn`; expected result is failure before implementations exist.

- [ ] **Step 3: Implement the smallest passing primitives**

Keep validation at constructors and make arithmetic explicit. Do not silently round or convert currencies.

- [ ] **Step 4: Run targeted and package checks**

Run `moon test src/types --deny-warn`, `moon check --deny-warn`, and `moon info --deny-warn`. Expected result: all type tests pass and no generated interface drift remains unexplained.

- [ ] **Step 5: Commit**

Commit as `feat: add fixed income domain primitives`.

### Task 3: Implement calendars, day counts, and schedule generation

**Files:**
- Create: `src/calendar/holiday.mbt`.
- Create: `src/calendar/business_day.mbt`.
- Create: `src/calendar/day_count.mbt`.
- Create: `src/calendar/schedule.mbt`.
- Create: `src/calendar/calendar_test.mbt`.

**Interfaces:**
- `HolidayCalendar` answers whether a date is a holiday and adjusts dates under a selected convention.
- `DayCount` calculates year fractions for Actual/360, Actual/365 Fixed, Actual/Actual, 30/360 US, and 30E/360.
- `Schedule` returns accrual periods with unadjusted and adjusted payment dates.

- [ ] **Step 1: Write failing calendar tests**

Test leap years, month-end roll, following and modified-following adjustment, weekend/holiday combinations, each day-count convention, and short first/last periods.

- [ ] **Step 2: Implement holiday and business-day logic**

Use an explicit holiday set plus weekend policy. Preserve unadjusted dates in schedule records so callers can audit adjustments.

- [ ] **Step 3: Implement day-count rules**

Document endpoint inclusion and the exact Actual/Actual convention used. Reject reversed ranges unless the API explicitly supports signed fractions.

- [ ] **Step 4: Implement schedule generation**

Generate periods from maturity backwards or forwards according to a documented rule, then apply business-day adjustment only to payment dates.

- [ ] **Step 5: Run tests and commit**

Run `moon test src/calendar --deny-warn` and commit as `feat: add calendars day counts and schedules`.

### Task 4: Implement cash-flow generation and loan amortization

**Files:**
- Create: `src/cashflow/cash_flow.mbt`.
- Create: `src/cashflow/fixed_coupon.mbt`.
- Create: `src/cashflow/amortization.mbt`.
- Create: `src/cashflow/accrual.mbt`.
- Create: `src/cashflow/cashflow_test.mbt`.

**Interfaces:**
- `CashFlow` contains payment date, amount, currency, kind, and audit label.
- Fixed-coupon generation consumes a schedule and produces interest/principal flows.
- Amortization supports equal principal, equal payment, and explicit prepayment events.
- Accrued-interest calculation consumes a settlement date and a schedule period.

- [ ] **Step 1: Write failing cash-flow tests**

Verify coupon count, final principal, equal-principal balance reduction, equal-payment balance reduction, prepayment as a separate flow, and accrued interest before/after coupon dates.

- [ ] **Step 2: Implement fixed-coupon cash flows**

Keep cash-flow ordering deterministic by payment date, then kind, then insertion order. Reject duplicate or contradictory prepayment events.

- [ ] **Step 3: Implement amortization schedules**

Use explicit outstanding balance and rounding policy; ensure the final principal closes the balance within the declared monetary precision.

- [ ] **Step 4: Implement accrued interest**

Return a structured result with accrual fraction, accrued amount, and the period used for calculation.

- [ ] **Step 5: Run tests and commit**

Run `moon test src/cashflow --deny-warn` and commit as `feat: generate fixed income cash flows`.

### Task 5: Implement fixed-income instruments

**Files:**
- Create: `src/instrument/instrument.mbt`.
- Create: `src/instrument/fixed_rate_bond.mbt`.
- Create: `src/instrument/zero_coupon_note.mbt`.
- Create: `src/instrument/amortizing_loan.mbt`.
- Create: `src/instrument/instrument_test.mbt`.

**Interfaces:**
- Each instrument exposes an evaluation date, currency, and deterministic cash-flow generation method.
- Fixed-rate bonds accept coupon, frequency, day count, calendar, business-day convention, and maturity.
- Zero-coupon notes produce principal-only maturity cash flow.
- Amortizing loans accept principal, rate, term, payment rule, calendar, and optional prepayment events.

- [ ] **Step 1: Write instrument construction and cash-flow tests**

Cover invalid maturity, zero/negative principal, coupon schedule, zero-coupon payment, loan balance closure, and prepayment impact.

- [ ] **Step 2: Implement instrument records and validation**

Keep input validation separate from cash-flow calculation so errors are deterministic and testable.

- [ ] **Step 3: Add future extension interfaces**

Define minimal floating-rate, callable, and cash-flow-tree data boundaries with explicit unsupported-operation errors; provide one deterministic example per interface.

- [ ] **Step 4: Run tests and commit**

Run `moon test src/instrument --deny-warn` and commit as `feat: add bond note and loan instruments`.

### Task 6: Implement discount curves and pricing

**Files:**
- Create: `src/curve/discount_curve.mbt`.
- Create: `src/curve/flat_curve.mbt`.
- Create: `src/curve/piecewise_curve.mbt`.
- Create: `src/pricing/present_value.mbt`.
- Create: `src/pricing/yield_solver.mbt`.
- Create: `src/pricing/pricing_test.mbt`.

**Interfaces:**
- `DiscountCurve` provides a reference date and a discount factor lookup.
- `FlatCurve` discounts using a documented compounding rule.
- `PiecewiseCurve` validates monotonic node dates and uses documented interpolation.
- `present_value` consumes any cash-flow-producing instrument and any `DiscountCurve`.
- Yield solving returns yield, iterations, residual, and convergence status.

- [ ] **Step 1: Write failing curve and PV tests**

Use hand-computable zero-coupon and fixed-coupon cases. Test reference-date mismatch, missing nodes, non-monotonic nodes, zero-rate behavior, and positive/negative rate shifts.

- [ ] **Step 2: Implement curve validation and lookup**

Do not extrapolate silently. Return explicit errors when a date is outside the supported curve domain.

- [ ] **Step 3: Implement present value**

Sum future cash flows multiplied by curve discount factors and expose a stable result record with PV and cash-flow count.

- [ ] **Step 4: Implement robust yield solving**

Use bounded interval expansion followed by bisection or another verified bracketed method. Make tolerance and maximum iterations configurable.

- [ ] **Step 5: Run tests and commit**

Run `moon test src/curve --deny-warn` and `moon test src/pricing --deny-warn`; commit as `feat: add discount curves and present value` and `feat: solve fixed income yields`.

### Task 7: Implement duration, convexity, and stress scenarios

**Files:**
- Create: `src/pricing/risk_metrics.mbt`.
- Create: `src/pricing/clean_dirty.mbt`.
- Create: `src/scenario/curve_shock.mbt`.
- Create: `src/scenario/stress_result.mbt`.
- Create: `src/scenario/scenario_test.mbt`.

**Interfaces:**
- Pricing exposes clean price, dirty price, accrued interest, Macaulay duration, modified duration, convexity, and sensitivity.
- Scenario functions accept a base curve and an explicit shock definition, returning baseline and shocked results.

- [ ] **Step 1: Write failing analytics tests**

Verify clean plus accrued equals dirty, zero-coupon duration equals time to payment, duration is stable under zero shock, and convexity/sensitivity signs match fixed cash-flow behavior.

- [ ] **Step 2: Implement price decomposition and risk metrics**

Reuse the same cash-flow and yield definitions used by pricing; do not introduce alternate conventions in the risk package.

- [ ] **Step 3: Implement parallel and node shocks**

Clone or wrap curves without mutating the base curve. Return an auditable shock description with results.

- [ ] **Step 4: Run tests and commit**

Run `moon test src/pricing --deny-warn` and `moon test src/scenario --deny-warn`; commit as `feat: add duration convexity and stress analysis`.

### Task 8: Add runnable examples, CLI, and human documentation

**Files:**
- Create: `cmd/fixedincome/main.mbt`.
- Create: `examples/bond_pricing/README.mbt.md`.
- Create: `examples/loan_schedule/README.mbt.md`.
- Create: `README.md` and `README.mbt.md` if the current MoonBit convention supports tested README blocks.
- Create: `LICENSE`.
- Create: `NOTICE`.
- Create: `CHANGELOG.md`.
- Create: `docs/osc2026-checklist.md`.
- Create: `docs/formula-notes.md`.

**Interfaces:**
- The CLI accepts a built-in bond and loan example without external data files and prints deterministic results.
- README documents installation, package imports, examples, supported scope, non-goals, limitations, license, sources, and non-investment-advice status.

- [ ] **Step 1: Write executable example expectations**

Document expected payment dates, PV, yield, duration, convexity, and loan final balance for fixed sample inputs.

- [ ] **Step 2: Implement the CLI as a thin adapter**

Use only public library APIs; keep output stable enough for smoke tests.

- [ ] **Step 3: Add formula and source notes**

List public financial mathematics references and market-convention references without copying implementation code. State that no third-party source code was incorporated.

- [ ] **Step 4: Add the OSC checklist**

Include explicit checks for public repository, README, examples, CI, tests, build, MoonCakes publication, history, scope, source/license, effective MoonBit lines, branch, and single-author history.

- [ ] **Step 5: Run example and documentation tests and commit**

Run `moon test --deny-warn` and commit as `docs: add usage formulas and source notes`, then `feat: add fixed income demonstration cli`.

### Task 9: Add CI and release configuration

**Files:**
- Create: `.github/workflows/check.yml`.
- Create: `.github/workflows/publish.yml`.
- Create: `.github/ISSUE_TEMPLATE/bug_report.md`.
- Create: `.github/PULL_REQUEST_TEMPLATE.md`.

**Interfaces:**
- `check.yml` runs on pushes and pull requests across supported operating systems or the exact subset supported by the project’s native dependencies.
- `publish.yml` is manually triggered and consumes only a GitHub Actions secret for MoonCakes credentials.

- [ ] **Step 1: Adapt the official community template**

Include checkout with credentials disabled, MoonBit installation, `moon version --all`, `moon update`, `moon check --target all`, `moon test --target all`, formatting diff, and info diff.

- [ ] **Step 2: Add strict local commands to CI**

Run the exact requested commands and retain a clearly labelled fallback if the current toolchain reports an unsupported flag. Never make CI green by suppressing warnings.

- [ ] **Step 3: Add publication workflow**

Run check/test before `moon publish`; write the secret to the toolchain credentials path only during the step and remove it immediately afterward.

- [ ] **Step 4: Validate workflow YAML and commit**

Run a YAML parser if available, `moon fmt`, `moon info`, `moon check`, and `moon test`; commit as `ci: add MoonBit checks and MoonCakes publish workflow`.

### Task 10: Expand tests and effective source scale without filler

**Files:**
- Modify: all package test files.
- Create: `tests/golden/` fixtures for schedules and pricing.
- Create: `docs/architecture.md`.
- Create: `docs/benchmarks.md`.

**Interfaces:**
- Tests remain deterministic and do not depend on remote market data.
- Fixtures are human-readable and map to documented formulas.

- [ ] **Step 1: Add cross-package integration tests**

Exercise a bond from date schedule through cash flow, curve, PV, yield, duration, convexity, and stress output; exercise a loan through amortization, prepayment, and final balance.

- [ ] **Step 2: Add negative-path and invariant tests**

Test monotonic cash-flow dates, balance closure, price decomposition, zero-shock identity, curve domain errors, and reproducibility.

- [ ] **Step 3: Add architecture and benchmark notes**

Explain package ownership and include a reproducible command for counting only `.mbt` lines, excluding generated files, tests if separately reported, and docs.

- [ ] **Step 4: Run full verification and commit**

Run `moon check --deny-warn`, `moon test --deny-warn`, `moon fmt`, and `moon info`; commit as `test: cover fixed income integration paths`.

### Task 11: Establish authentic commit history and repository metadata

**Files:**
- Modify: `README.md`, `CHANGELOG.md`, `docs/osc2026-checklist.md`.
- Repository metadata: local Git configuration and branches only.

**Interfaces:**
- At least 12 substantive commits, all by the authenticated account owner, with no synthetic contributor lines.

- [ ] **Step 1: Inspect author identity**

Use the current `gh auth` identity and local Git configuration. If the identity is unavailable, stop before pushing and request the user to complete authorization rather than guessing.

- [ ] **Step 2: Make each commit describe a real increment**

Use conventional messages already listed in tasks; do not create empty commits or split a whitespace-only change into a fake commit.

- [ ] **Step 3: Verify history**

Run `git log --format='%h %an <%ae> %s'`, count commits, check for `Co-authored-by`, and verify every author matches the account owner.

- [ ] **Step 4: Commit metadata updates**

Commit as `chore: document release readiness and repository provenance`.

### Task 12: Verify, create, and push GitHub and GitLink repositories

**Files:**
- No source changes expected unless remote-specific documentation links need correction.

**Interfaces:**
- GitHub and GitLink each expose the same complete source tree, `main` default branch, readable README, license, CI, and history.

- [ ] **Step 1: Run the complete local verification gate**

Run `moon fmt --deny-warn`, `moon info --deny-warn`, `moon check --deny-warn`, `moon test --deny-warn`, example smoke tests, `git diff --check`, and the repository checklist. Record exit codes and output summaries in `progress.md`.

- [ ] **Step 2: Confirm GitHub authorization without reading unrelated credentials**

Use `gh auth status` and `gh api user --jq '.login'`; the login must be the current authorized user, not a cached or guessed account.

- [ ] **Step 3: Create the GitHub repository through `gh`**

Create a public repository named `moonbit-fixedincome`, set `origin` to the created repository, rename the local branch to `main`, and push with the authenticated `gh` path.

- [ ] **Step 4: Create the GitLink repository through its current authenticated account**

Use the user-provided GitLink account only at action time, avoid embedding the password in a command string, use an interactive/credential-helper flow where possible, create the public repository, set a separate remote, rename its default branch to `main`, and push the same history.

- [ ] **Step 5: Verify both remotes**

Inspect remote URLs, branch tracking, default branch through each host’s public page/API, tree contents, commit authors, and repository visibility. Do not claim success if a host cannot be queried.

- [ ] **Step 6: Commit only any verified link corrections**

If README links changed, run the complete verification gate again and commit as `docs: finalize public repository links` before pushing both remotes again.

### Task 13: Publish or verify MoonCakes release readiness

**Files:**
- Modify: `README.md`, `docs/osc2026-checklist.md`, `CHANGELOG.md` only if the registry requires a final version or link.

- [ ] **Step 1: Inspect package metadata and current MoonCakes credentials state**

Use `moon info`, `moon package`, and the local toolchain’s documented publish command. Never print credentials.

- [ ] **Step 2: Run the publish workflow or local publish command**

Publish only after the complete verification gate passes. If publication needs a missing token or account permission, record the exact blocker and leave the repository publication workflow ready.

- [ ] **Step 3: Verify public package metadata**

Check package name, version, README, license, source URL, and dependency graph on MoonCakes. Update `docs/osc2026-checklist.md` with the observed URL and date.

- [ ] **Step 4: Final verification before handoff**

Re-run the complete gate, count effective MoonBit lines, inspect `git status`, verify no secrets are tracked, and report evidence rather than assumptions.

## Plan self-review

- Scope coverage: Tasks 2–7 cover every requested financial capability; Task 8 covers usage and provenance; Task 9 covers CI and publishing; Tasks 11–13 cover history, remotes, default branch, MoonCakes, and final self-check.
- Placeholder scan: no `TBD`, `TODO`, or unspecified “appropriate” step is required for execution; toolchain-dependent syntax is explicitly discovered before use.
- Type consistency: `DiscountCurve` is introduced in Task 6 and consumed by pricing and scenario tasks; instruments only generate cash flows, matching the design.
- Safety: credentials are action-time only; GitHub and GitLink creation/push are separated from local implementation and verified independently.
