# Benchmark fixtures

The benchmark uses a fixed 12-bond portfolio profile with a dated curve snapshot. The curve columns and terminology follow the U.S. Treasury daily treasury par yield curve publication; the repository keeps only the four tenors needed to describe the workload. The source is the Treasury data chart center: <https://home.treasury.gov/resource-center/data-chart-center/interest-rates>.

The MoonBit benchmark deliberately uses the same dates, notional progression, semiannual schedule, and a flat 4.35% discount curve so that the run is deterministic across targets. The CSV files are workload fixtures and are not a live market feed or investment recommendation.

Run it with:

```powershell
pwsh -NoProfile -File scripts/run-benchmark.ps1
```

The script records elapsed wall-clock time from the local run. Results must be treated as machine-specific measurements, not universal performance claims.
