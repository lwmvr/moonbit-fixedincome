# Repository self-review — 2026-08-22

This checklist records observable repository facts for the August MoonBit Hackathon delivery. It is separate from the application document and does not modify that document.

## Structure and reproducibility

- The module is a valid MoonBit project with `src/` packages and runnable examples under `cmd/`.
- `moon check --target all --deny-warn` passes.
- `moon test --target all --deny-warn` passes on wasm, wasm-gc, JavaScript, and native: 144 tests per target.
- `.github/workflows/check.yml` checks three operating systems, all targets, formatting, generated interface stability, examples, and the benchmark CLI.
- `benchmarks/` contains a dated curve fixture, a portfolio fixture, documented methodology, and a recorded local run.

## Public project metadata

- The default branch in this working tree is `main`; the GitHub remote is `https://github.com/lwmvr/moonbit-fixedincome.git`.
- `LICENSE` is Apache-2.0.
- `README.md` documents capabilities, package layout, examples, verification commands, benchmarks, and release flow without internal acceptance-process wording.
- `moon.mod` uses the `lwmvr/moonbit-fixedincome` namespace and version `0.2.0`.

## Source accounting

The repository script `scripts/count-moonbit-lines.ps1` excludes blank lines and comments and reports implementation/test lines separately. The current local result is:

| Measure | Lines |
| --- | ---: |
| Effective `.mbt`/generated interface lines | 8,093 |
| Implementation lines | 6,544 |
| Test lines | 1,549 |

This is a transparent count from the repository script; it includes generated package interfaces and reports implementation/test lines separately.

## Benchmark evidence

The checked-in sample run covers 12 instruments and 57 cash flows. The recorded present value is `28310.35128714016`, with a local elapsed wall-clock measurement of `183.869 ms`; the benchmark runner records elapsed wall-clock time and toolchain versions. Re-run with `powershell -ExecutionPolicy Bypass -File scripts/run-benchmark.ps1` before comparing machines.

## Release checks

- `moon publish --dry-run` packaging checks were previously verified locally.
- Actual MoonCakes publication must be verified from the authenticated release environment after the GitHub commit is available. No publication is claimed by this checklist unless the command returns success.
- `docs/osc2026-application.md` is intentionally left outside the change set.
