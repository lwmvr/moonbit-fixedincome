$ErrorActionPreference = "Stop"
$toolchain = moon version --all 2>&1
$timer = [System.Diagnostics.Stopwatch]::StartNew()
$output = moon run cmd/benchmark 2>&1
$timer.Stop()
Write-Output $toolchain
Write-Output $output
Write-Output ("elapsed_ms={0}" -f $timer.Elapsed.TotalMilliseconds.ToString("F3"))
