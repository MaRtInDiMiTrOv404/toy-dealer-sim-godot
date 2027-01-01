# Restore Toy Dealer Sim assets from assets_b64 parts (Windows PowerShell)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifest = Get-Content (Join-Path $root "assets_b64\manifest.json") -Raw | ConvertFrom-Json
$b64 = ""
for ($i = 0; $i -lt $manifest.parts; $i++) {
  $b64 += Get-Content (Join-Path $root ("assets_b64\part{0:d2}.b64" -f $i)) -Raw
}
$data = [Convert]::FromBase64String($b64)
$tmp = Join-Path $root "assets_restored.zip"
[IO.File]::WriteAllBytes($tmp, $data)
Expand-Archive -Path $tmp -DestinationPath $root -Force
Remove-Item $tmp
Write-Host "GOTOVO: assets restored. Open Godot 4 -> Import -> project.godot -> Play (F5)."
Read-Host "Press Enter"
