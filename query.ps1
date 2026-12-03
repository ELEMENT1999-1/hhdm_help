# hhdm-help query — local grep without AI
param(
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Query = @(),
  [string]$Path = "docs",
  [switch]$Regex,
  [switch]$List,
  [string]$SkillRoot = ""
)

$ErrorActionPreference = "Stop"

if (-not $SkillRoot) {
  $here = Split-Path -Parent $MyInvocation.MyCommand.Path
  if (Test-Path (Join-Path $here "SKILL.md")) { $SkillRoot = $here }
  elseif (Test-Path (Join-Path $here "hhdm-help\SKILL.md")) { $SkillRoot = Join-Path $here "hhdm-help" }
  else { $SkillRoot = $here }
}

$searchRoot = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $SkillRoot $Path }
if (-not (Test-Path $searchRoot)) {
  Write-Error "Path not found: $searchRoot"
  exit 1
}

if (-not $Query -or $Query.Count -eq 0) {
  Write-Host "Usage: .\query.ps1 [-Path docs] [-Regex] [-List] <keyword> [more keywords...]"
  Write-Host "Example: .\query.ps1 tyre mileage"
  exit 1
}

$files = Get-ChildItem $searchRoot -Recurse -File -Include *.md,*.csv,*.txt,*.json -ErrorAction SilentlyContinue
$hits = @()

foreach ($f in $files) {
  $content = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
  if (-not $content) { continue }

  $ok = $true
  foreach ($q in $Query) {
    if ($Regex) {
      if ($content -notmatch $q) { $ok = $false; break }
    } else {
      if ($content -notlike "*$q*") { $ok = $false; break }
    }
  }
  if ($ok) { $hits += $f }
}

if ($List -or $hits.Count -gt 40) {
  $hits | ForEach-Object { $_.FullName.Substring($SkillRoot.Length).TrimStart('\') }
  Write-Host "---"
  Write-Host ("files_with_hits=" + $hits.Count)
  exit $(if ($hits.Count -eq 0) { 1 } else { 0 })
}

foreach ($f in $hits) {
  $rel = $f.FullName.Substring($SkillRoot.Length).TrimStart('\')
  $lines = Get-Content $f.FullName
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    $matched = $true
    foreach ($q in $Query) {
      if ($Regex) { if ($line -notmatch $q) { $matched = $false; break } }
      else { if ($line -notlike "*$q*") { $matched = $false; break } }
    }
    if ($matched) {
      $preview = $line.Trim()
      if ($preview.Length -gt 200) { $preview = $preview.Substring(0, 200) + "…" }
      Write-Host ("{0}:{1}: {2}" -f $rel, ($i + 1), $preview)
    }
  }
}

Write-Host ("---")
Write-Host ("files_with_hits=" + $hits.Count)
exit $(if ($hits.Count -eq 0) { 1 } else { 0 })
