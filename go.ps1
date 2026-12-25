$ErrorActionPreference = "Stop"
$b = "https://yanyuan-hub.github.io/stm"
$s = (Get-ItemProperty "HKCU:\Software\Valve\Steam").SteamPath
if (-not $s) { Write-Host "未找到 Steam"; exit 1 }

@("dwmapi.dll","OpenSteamTool.dll","xinput1_4.dll") | ForEach-Object {
    if (-not (Test-Path "$s\$_")) {
        Invoke-WebRequest "$b/$_" -OutFile "$s\$_" -UseBasicParsing
    }
}

$luaDir = Join-Path $s "config\lua"
if (-not (Test-Path $luaDir)) { New-Item -ItemType Directory -Path $luaDir | Out-Null }
Invoke-WebRequest "$b/413150.lua" -OutFile (Join-Path $luaDir "413150.lua") -UseBasicParsing

if (Test-Path (Join-Path $s "hid.dll")) { Remove-Item (Join-Path $s "hid.dll") -Force }
$old = Join-Path $s "config\stplug-in"
if (Test-Path $old) { Remove-Item $old -Recurse -Force }

Get-Process steam -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2
Start-Process (Join-Path $s "steam.exe")

Write-Host "星露谷物语入库完成，Steam 已重启" -ForegroundColor Green