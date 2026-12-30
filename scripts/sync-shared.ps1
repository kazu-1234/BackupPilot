# 部品の版と共通のライセンス原文を、隣の WinUiAppTemplate\Shared（正本）から写す。
# BackupPilot は共通のプログラムを使わない独立したアプリなので、Shared を丸ごとは持たず、次の 2 つだけを受け取る。
#   Shared\WinUiVersions.props : Windows App SDK などの版（BackupPilot.csproj が読む）
#   licenses\<部品名>          : 正本にも同じ名前があるフォルダだけを上書きする
# 正本が隣に無い PC では何もしない（リポに入っている写しでビルドできる）。

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path (Split-Path -Parent $root) "WinUiAppTemplate\Shared"
$versions = Join-Path $source "WinUiVersions.props"
if (-not (Test-Path $versions)) {
    Write-Host "skip: $source not found (using the copy committed in this repo)"
    exit 0
}

$dest = Join-Path $root "Shared"
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Copy-Item $versions $dest -Force

Get-ChildItem (Join-Path $root "licenses") -Directory | ForEach-Object {
    $master = Join-Path $source "licenses\$($_.Name)"
    if (Test-Path $master) { Copy-Item (Join-Path $master "*") $_.FullName -Recurse -Force }
}
Write-Host "synced: $source -> $root"
exit 0
