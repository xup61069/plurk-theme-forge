param(
  [Parameter(Mandatory=$true)][int]$ThemeTab,
  [string]$CssFile = 'F:\temp\plurk-obsidian-theme.css',
  [string]$CompiledOut = ''
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$raw = Get-Content -LiteralPath $CssFile -Raw -Encoding UTF8
$json = $raw | ConvertTo-Json -Compress
$js = @"
(async () => {
  const ta = document.getElementById('custom-css');
  if (!ta) return { error: 'no textarea', title: document.title };
  const text = $json;
  ta.value = text;
  document.getElementById('save-custom-css').click();
  await new Promise(r => setTimeout(r, 3500));
  const res = await fetch('/Users/getCustomCss?user_id=8081357&_=' + Date.now(), { cache: 'no-store' });
  const t = await res.text();
  return { rawLen: text.length, status: res.status, savedLen: t.length, head: t.slice(0, 80), tail: t.slice(-160), text: t };
})()
"@
$tmp = [IO.Path]::GetTempFileName() + '.js'
try {
  Set-Content -LiteralPath $tmp -Value $js -Encoding UTF8
  $out = & (Join-Path $PSScriptRoot 'run-eval.ps1') -Tab $ThemeTab -JsFile $tmp -OutFile ([IO.Path]::ChangeExtension($tmp, '.out.json'))
  $obj = if (Test-Path ([IO.Path]::ChangeExtension($tmp, '.out.json'))) { Get-Content ([IO.Path]::ChangeExtension($tmp, '.out.json')) -Raw -Encoding UTF8 | ConvertFrom-Json -Depth 20 } else { $out | ConvertFrom-Json -Depth 20 }
  if ($obj.error) { Write-Output ("ERROR: " + ($obj | ConvertTo-Json -Compress)); exit 1 }
  if ($CompiledOut -and $obj.text) { Set-Content -LiteralPath $CompiledOut -Value $obj.text -Encoding UTF8 -NoNewline }
  [pscustomobject]@{ RawLen = $obj.rawLen; Status = $obj.status; SavedLen = $obj.savedLen; Head = $obj.head; Tail = $obj.tail } | Format-List
} finally {
  Remove-Item -LiteralPath $tmp, ([IO.Path]::ChangeExtension($tmp, '.out.json')) -ErrorAction SilentlyContinue
}
