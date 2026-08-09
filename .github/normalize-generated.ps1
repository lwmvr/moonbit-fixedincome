$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

Get-ChildItem -Path . -Filter "pkg.generated.mbti" -Recurse -File | ForEach-Object {
  $text = [System.IO.File]::ReadAllText($_.FullName)
  $normalized = $text.TrimEnd([char]13, [char]10) + [Environment]::NewLine
  [System.IO.File]::WriteAllText($_.FullName, $normalized, $utf8NoBom)
}
