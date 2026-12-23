param([Parameter(Mandatory=$true)][string]$Name, [string]$ArgsJson = '{}', [string]$ArgsFile = '', [switch]$Raw)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if ($ArgsFile) { $ArgsJson = Get-Content -LiteralPath $ArgsFile -Raw -Encoding UTF8 }
$tok = (Get-Content "$env:USERPROFILE\.local\share\browse\relay-token" -Raw).Trim()
$headers = @{ Authorization = "Bearer $tok"; 'OpenCode-Browser-Client' = 'manual' }
# Build body as UTF-8 bytes
$bodyObj = @{ name = $Name; arguments = ($ArgsJson | ConvertFrom-Json -Depth 100) } | ConvertTo-Json -Depth 100 -Compress
$bytes = [Text.Encoding]::UTF8.GetBytes($bodyObj)
for ($i = 0; $i -lt 3; $i++) {
  try {
    $r = Invoke-WebRequest -Uri 'http://127.0.0.1:19988/tools/call' -Method Post -Headers $headers -Body $bytes -ContentType 'application/json; charset=utf-8' -TimeoutSec 120 -UseBasicParsing
    $json = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) | ConvertFrom-Json -Depth 100
    if ($Raw) {
      if ($json.PSObject.Properties.Name -contains 'structuredContent') { $json.structuredContent | ConvertTo-Json -Depth 100 -Compress } else { $json | ConvertTo-Json -Depth 100 -Compress }
    } else {
      if ($json.PSObject.Properties.Name -contains 'structuredContent') { $json.structuredContent | ConvertTo-Json -Depth 100 } else { $json | ConvertTo-Json -Depth 100 }
    }
    exit 0
  } catch {
    if ($i -eq 2) { Write-Error $_.Exception.Message; exit 1 }
    Start-Sleep -Milliseconds 400
  }
}
