param(
  [string]$Root = (Get-Location).Path
)

$sourceRoot = Join-Path $Root "src"
$commandRoot = Join-Path $Root "cmd"
$files = @()
foreach ($directory in @($sourceRoot, $commandRoot)) {
  if (Test-Path -LiteralPath $directory) {
    $files += Get-ChildItem -LiteralPath $directory -Recurse -File -Filter *.mbt
  }
}

$rows = foreach ($file in $files | Sort-Object FullName) {
  $effective = 0
  $tests = 0
  $inBlockComment = $false
  foreach ($line in Get-Content -LiteralPath $file.FullName) {
    $text = $line.Trim()
    if ($inBlockComment) {
      if ($text.Contains("|#")) { $inBlockComment = $false }
      continue
    }
    if ($text.StartsWith("#|")) {
      if (-not $text.Contains("|#")) { $inBlockComment = $true }
      continue
    }
    if ($text.Length -eq 0 -or $text.StartsWith("//")) { continue }
    $effective++
    if ($file.Name.EndsWith("_test.mbt")) { $tests++ }
  }
  [PSCustomObject]@{
    Package = $file.Directory.Name
    File = $file.FullName.Substring($Root.Length + 1)
    EffectiveLines = $effective
    TestLines = $tests
    ImplementationLines = $effective - $tests
  }
}

Write-Output "Effective MoonBit source accounting"
$rows | Format-Table -AutoSize
$total = ($rows | Measure-Object -Property EffectiveLines -Sum).Sum
$tests = ($rows | Measure-Object -Property TestLines -Sum).Sum
$implementation = ($rows | Measure-Object -Property ImplementationLines -Sum).Sum
Write-Output ("TOTAL_EFFECTIVE_LINES={0}" -f $total)
Write-Output ("IMPLEMENTATION_LINES={0}" -f $implementation)
Write-Output ("TEST_LINES={0}" -f $tests)

Write-Output "Per-package totals"
$rows | Group-Object Package | ForEach-Object {
  $groupTotal = ($_.Group | Measure-Object -Property EffectiveLines -Sum).Sum
  $groupImplementation = ($_.Group | Measure-Object -Property ImplementationLines -Sum).Sum
  $groupTests = ($_.Group | Measure-Object -Property TestLines -Sum).Sum
  "{0}: total={1}, implementation={2}, tests={3}" -f $_.Name, $groupTotal, $groupImplementation, $groupTests
}
