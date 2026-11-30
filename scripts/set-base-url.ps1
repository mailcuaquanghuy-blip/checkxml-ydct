<#
.SYNOPSIS
    Cập nhật Base URL (GitHub Pages hoặc custom domain) vào latest-app.json và latest-rulepack.json.
.EXAMPLE
    .\scripts\set-base-url.ps1 -BaseUrl "https://ten-tai-khoan.github.io/MinicheckXML-deploy"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$BaseUrl
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$base = $BaseUrl.TrimEnd("/")

$appPath = Join-Path $repoRoot "latest-app.json"
$app = Get-Content $appPath -Raw -Encoding UTF8 | ConvertFrom-Json
$app.url = "$base/releases/$($app.filename)"
[System.IO.File]::WriteAllText(
    $appPath,
    ($app | ConvertTo-Json -Depth 4) + "`n",
    [System.Text.UTF8Encoding]::new($false)
)

$rpPath = Join-Path $repoRoot "latest-rulepack.json"
$rp = Get-Content $rpPath -Raw -Encoding UTF8 | ConvertFrom-Json
$rp.url = "$base/rules/history/$($rp.filename)"
$rp.public_key_url = "$base/rules/dev-public.key"
[System.IO.File]::WriteAllText(
    $rpPath,
    ($rp | ConvertTo-Json -Depth 4) + "`n",
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host "Đã cập nhật Base URL thành công:" -ForegroundColor Green
Write-Host "  latest-app.json      -> $($app.url)"
Write-Host "  latest-rulepack.json -> $($rp.url)"
