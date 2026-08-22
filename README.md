# moonbit-fixedincome

Deterministic fixed-income cash-flow generation, pricing, curve construction, and risk analytics for MoonBit.

## What it provides

- Gregorian dates, day-count conventions, holiday calendars, business-day adjustment, and schedule generation.
- Fixed-rate bonds, zero-coupon notes, floating-rate notes, amortizing loans, prepayment rules, callable exercise schedules, and payment events.
- Cash-flow books, ledgers, forecasts, waterfalls, validation reports, and portfolio aggregation.
- Flat, piecewise, quoted, forward, calibrated, and key-rate discount-curve utilities.
- Present value, yield solving, duration, convexity, DV01, key-rate shifts, cash-flow matching, attribution, and stress analysis.
- Reproducible benchmark fixtures and a runnable benchmark CLI.

The library is deliberately deterministic and provider-neutral: it does not fetch live prices or provide investment advice. Applications supply their own market data through the curve and quote APIs.

## Quick start

```bash
moon run cmd/fixedincome
moon run cmd/benchmark
```

The core flow is separated from discounting:

```text
types → calendar → cashflow → instrument → pricing → scenario
                                      ↑
                                    curve
```

## Package map

| Package | Purpose |
| --- | --- |
| `src/types` | Dates, money, rates, compounding, and domain errors |
| `src/calendar` | Holidays, business days, day counts, and schedules |
| `src/cashflow` | Cash-flow books, amortization, floating resets, forecasts, and waterfalls |
| `src/instrument` | Bonds, notes, loans, lifecycle, and exercise metadata |
| `src/curve` | Quotes, discount curves, forwards, calibration, and diagnostics |
| `src/pricing` | Present value, yield, risk, matching, and attribution |
| `src/scenario` | Trees, portfolios, stress matrices, and reports |
| `src/portfolio` | Holdings, exposure, weights, and aggregate valuation |
| `src/analytics` | Projection timelines and risk snapshots |
| `src/quality` | Reusable validation findings and reports |

## Development and verification

```bash
moon version --all
moon update
moon check --target all --deny-warn
moon test --target all --deny-warn
moon fmt --check
moon info
moon run cmd/fixedincome
moon run cmd/benchmark
```

For the benchmark and boundary suite:

```powershell
pwsh -NoProfile -File scripts/run-benchmark.ps1
pwsh -NoProfile -File scripts/run-boundary-check.ps1
```

The GitHub Actions workflow runs the same checks on Ubuntu, macOS, and Windows. The manual publish workflow repeats the quality gates before invoking `moon publish` with a GitHub Secret.

## Benchmark

The fixed benchmark uses a dated curve fixture and a 12-instrument portfolio. See [`benchmarks/README.md`](benchmarks/README.md), [`benchmarks/results.md`](benchmarks/results.md), and [`docs/benchmarking.md`](docs/benchmarking.md) for provenance, workload, and recorded machine-specific results.

## License and provenance

This repository is released under the Apache License 2.0. Formula and market-convention references are listed in [`docs/formula-notes.md`](docs/formula-notes.md). No third-party implementation source is copied into the repository; external data fixtures are documented where used.
