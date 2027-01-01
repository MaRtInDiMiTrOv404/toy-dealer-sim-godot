# Възстановява 3D моделите и звуците на Toy Dealer Sim от assets_b64/
# Пуска се с двоен клик на restore_assets.bat (Windows, без Python).
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$partsDir = Join-Path $root "assets_b64"
$manifest = Get-Content (Join-Path $partsDir "manifest.json") -Raw | ConvertFrom-Json

$sb = New-Object System.Text.StringBuilder
for ($i = 0; $i -lt $manifest.parts; $i++) {
    $part = Join-Path $partsDir ("part{0:d2}.b64" -f $i)
    if (-not (Test-Path $part)) { Write-Host "GRESKA: lipsva $part"; pause; exit 1 }
    [void]$sb.Append((Get-Content $part -Raw))
}
$bytes = [Convert]::FromBase64String($sb.ToString())
$archive = Join-Path $root "assets_restored.zip"
[IO.File]::WriteAllBytes($archive, $bytes)

$hash = (Get-FileHash $archive -Algorithm SHA256).Hash.ToLower()
if ($hash -ne $manifest.sha256) {
    Write-Host "GRESKA: hash-at ne savpada - failovete sa povredeni pri svalyane."
    pause; exit 1
}

Expand-Archive -Path $archive -DestinationPath $root -Force
Remove-Item $archive
Write-Host "GOTOVO: vazstanoveni $($manifest.files) faila v assets/ ($($manifest.glb) GLB modela, $($manifest.ogg) zvuka). Hash-at savpada."
Write-Host "Sega otvori Godot 4 -> Import -> project.godot -> Play (F5)."
pause
