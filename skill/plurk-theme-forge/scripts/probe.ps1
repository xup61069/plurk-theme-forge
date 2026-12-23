param(
  [Parameter(Mandatory=$true)][int]$ThemeTab,
  [Parameter(Mandatory=$true)][string]$ProbeFile,
  [int]$ProfileTab = 0,
  [string]$ProdFile = 'F:\temp\plurk-obsidian-theme.css',
  [string]$OutCompiled = '',
  [string]$EvalFile = '',
  [string]$EvalOut = '',
  [string]$ProfileUrl = 'https://www.plurk.com/xup61069'
)
# Safe compiler probe: saves a tiny probe CSS, optionally reloads the profile tab and runs an eval,
# then ALWAYS restores the production CSS (default F:\temp\plurk-obsidian-theme.css) in finally.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$here = $PSScriptRoot
$save = Join-Path $here 'save-theme.ps1'
$bcall = Join-Path $here 'bcall.ps1'
$runEval = Join-Path $here 'run-eval.ps1'

if (-not (Test-Path -LiteralPath $ProbeFile)) { throw "ProbeFile not found: $ProbeFile" }
if (-not (Test-Path -LiteralPath $ProdFile)) { throw "ProdFile not found: $ProdFile" }

$tmpCompiled = if ($OutCompiled) { $OutCompiled } else { Join-Path ([IO.Path]::GetTempPath()) ("probe-compiled-" + [guid]::NewGuid().ToString('N') + ".css") }
$probeOk = $false
$probeErr = $null
try {
  Write-Output "=== SAVING PROBE: $ProbeFile ==="
  & $save -ThemeTab $ThemeTab -CssFile $ProbeFile -CompiledOut $tmpCompiled | Out-Host
  $probeOk = $true
  if ($ProfileTab -ne 0) {
    & $bcall navigate -ArgsJson (@{ tab = $ProfileTab; url = $ProfileUrl } | ConvertTo-Json -Compress) -Raw | Out-Host
    Start-Sleep -Seconds 4
    $finish = Join-Path $here 'finish-animations.js'
    if (Test-Path -LiteralPath $finish) { & $runEval -Tab $ProfileTab -JsFile $finish | Out-Null }
    if ($EvalFile) {
      Write-Output "=== EVAL ON PROBE ==="
      if ($EvalOut) { & $runEval -Tab $ProfileTab -JsFile $EvalFile -OutFile $EvalOut | Out-Host } else { & $runEval -Tab $ProfileTab -JsFile $EvalFile | Out-Host }
    }
  }
  Write-Output "=== PROBE COMPILED: $tmpCompiled ==="
  if (Test-Path -LiteralPath $tmpCompiled) {
    $pc = Get-Content -LiteralPath $tmpCompiled -Raw -Encoding UTF8
    Write-Output ("compiledLen=" + $pc.Length)
    Write-Output $pc
  }
} catch {
  $probeErr = $_.Exception.Message
  Write-Output ("PROBE ERROR: " + $probeErr)
} finally {
  Write-Output "=== RESTORING PRODUCTION CSS ==="
  try {
    & $save -ThemeTab $ThemeTab -CssFile $ProdFile | Out-Host
    if ($ProfileTab -ne 0) {
      & $bcall navigate -ArgsJson (@{ tab = $ProfileTab; url = $ProfileUrl } | ConvertTo-Json -Compress) -Raw | Out-Host
      Start-Sleep -Seconds 3
    }
  } catch {
    Write-Output ("RESTORE ERROR: " + $_.Exception.Message)
    Write-Output "MANUAL ACTION REQUIRED: re-save $ProdFile via the theme tab ($ThemeTab)."
  }
  if (-not $OutCompiled) { Remove-Item -LiteralPath $tmpCompiled -ErrorAction SilentlyContinue }
}
if ($probeErr) { exit 1 }
