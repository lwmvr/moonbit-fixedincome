# Benchmarking

The benchmark is intentionally small and deterministic: twelve fixed-rate bonds, 57 generated cash flows, one flat discount curve, and one portfolio present-value pass. The fixture provenance and units are documented in [`benchmarks/README.md`](../benchmarks/README.md).

Use `pwsh -NoProfile -File scripts/run-benchmark.ps1` to measure a local run. Always report the MoonBit version, operating system, command, instrument count, cash-flow count, present value, and elapsed wall-clock time together. A timing from one workstation must not be presented as a platform-independent guarantee.

Use `scripts/run-boundary-check.ps1` for the full all-target check/test plus both runnable examples.
