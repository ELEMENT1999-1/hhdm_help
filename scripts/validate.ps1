# PowerShell package validation (Windows / local)
param(
  [string]$SkillRoot = ""
)

$ErrorActionPreference = "Stop"
$fail = 0
function Ok($m) { Write-Host "OK:   $m" }
function Bad($m) { Write-Host "FAIL: $m" -ForegroundColor Red; $script:fail++ }

if (-not $SkillRoot) {
  $here = Split-Path -Parent $MyInvocation.MyCommand.Path
  $SkillRoot = Split-Path -Parent $here  # scripts/ -> skill root
}
if (-not (Test-Path (Join-Path $SkillRoot "SKILL.md"))) {
  # maybe repo root
  if (Test-Path (Join-Path $SkillRoot "hhdm-help\SKILL.md")) {
    $SkillRoot = Join-Path $SkillRoot "hhdm-help"
  }
}

Write-Host "Skill root: $SkillRoot"

$fm = Get-Content (Join-Path $SkillRoot "SKILL.md") -TotalCount 5 -ErrorAction SilentlyContinue
if ($fm -match 'name:\s*hhdm-help') { Ok "SKILL.md name" } else { Bad "SKILL.md name" }

$pages = @(Get-ChildItem (Join-Path $SkillRoot "docs\pages") -Filter *.md -File -Recurse -ErrorAction SilentlyContinue).Count
if ($pages -ge 131) { Ok "pages=$pages" } else { Bad "pages=$pages (need >=131)" }

$required = @(
  'docs\INDEX.md','docs\OPERATIONS.md','docs\api-endpoints.md','docs\api-writable-parameters.md',
  'docs\reverse\REVERSE-NOTES.md','docs\reverse\entity-fields-full.csv',
  'install.ps1','install.sh','version.json','templates\plugin-skeleton\PluginInfo.json'
)
foreach ($f in $required) {
  if (Test-Path (Join-Path $SkillRoot $f)) { Ok $f } else { Bad "missing $f" }
}

$leaks = Get-ChildItem $SkillRoot -Recurse -File -Include *.md,*.json,*.csv,*.txt,*.ps1,*.sh -ErrorAction SilentlyContinue |
  Select-String -Pattern 'ApiKey\s*[:=]\s*[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-' -ErrorAction SilentlyContinue
if ($leaks) { Bad "ApiKey pattern found ($($leaks.Count))" } else { Ok "no ApiKey pattern" }

# pattern built at runtime so this script does not self-match
$emailPat = 'er' + 'ic@climax-racing'
$email = Get-ChildItem (Join-Path $SkillRoot 'docs') -Recurse -File -Include *.md,*.txt,*.csv -ErrorAction SilentlyContinue |
  Select-String -Pattern $emailPat -ErrorAction SilentlyContinue
if ($email) { Bad "personal email found in docs" } else { Ok "no personal email in docs" }

if (Select-String -Path (Join-Path $SkillRoot 'install.ps1') -Pattern 'cloneCode' -Quiet) {
  Ok "install.ps1 cloneCode"
} else {
  Bad "install.ps1 missing cloneCode"
}

if ($fail -gt 0) {
  Write-Host "VALIDATION FAILED ($fail)" -ForegroundColor Red
  exit 1
}
Write-Host "VALIDATION PASSED" -ForegroundColor Green
exit 0
