param([int]$Tab = 1200517684, [Parameter(Mandatory=$true)][string]$JsFile, [string]$OutFile = '')
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$js = Get-Content -LiteralPath $JsFile -Raw -Encoding UTF8
$tmp = [IO.Path]::GetTempFileName()
try {
  $argsObj = @{ tab = $Tab; expression = $js } | ConvertTo-Json -Compress
  Set-Content -LiteralPath $tmp -Value $argsObj -Encoding UTF8 -NoNewline
  $raw = & "$PSScriptRoot\bcall.ps1" eval -ArgsFile $tmp -Raw
  $res = $raw | ConvertFrom-Json -Depth 100
  if ($res.PSObject.Properties.Name -contains 'value') {
    $val = $res.value
    if ($OutFile) {
      if ($val -is [string]) { Set-Content -LiteralPath $OutFile -Value $val -Encoding UTF8 -NoNewline }
      else { Set-Content -LiteralPath $OutFile -Value ($val | ConvertTo-Json -Depth 100) -Encoding UTF8 -NoNewline }
    }
    if ($val -is [string]) { $val } else { $val | ConvertTo-Json -Depth 100 }
  } else {
    $raw
  }
} finally {
  Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
}
