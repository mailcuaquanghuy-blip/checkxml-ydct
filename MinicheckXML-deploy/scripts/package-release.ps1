<#
.SYNOPSIS
    Đóng gói phiên bản mới của MinicheckXML vào cấu trúc repo deploy (releases/, rules/, manifests, SHA256SUMS.txt).
.EXAMPLE
    .\scripts\package-release.ps1 -SourceDir "D:\Deploy app\MinicheckXML-v1.9.1" -AppVersion "1.9.1" -BaseUrl "https://<user>.github.io/<repo>" -AppNotes "Cập nhật tính năng mới"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [Parameter(Mandatory = $false)]
    [string]$AppVersion,

    [Parameter(Mandatory = $false)]
    [string]$BaseUrl = "https://<GITHUB_USERNAME>.github.io/<REPO_NAME>",

    [Parameter(Mandatory = $false)]
    [string]$AppNotes = "",

    [Parameter(Mandatory = $false)]
    [string]$RulePackNotes = ""
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$srcPath = (Resolve-Path $SourceDir).Path
$exePath = Join-Path $srcPath "MinicheckXML.exe"

if (-not (Test-Path $exePath)) {
    throw "Không tìm thấy MinicheckXML.exe trong thư mục nguồn: $srcPath"
}

if ([string]::IsNullOrWhiteSpace($AppVersion)) {
    $AppVersion = (Get-Item $exePath).VersionInfo.ProductVersion.Trim()
}

$activeRuleFile = Join-Path $srcPath "rules\rulepack-active.txt"
if (-not (Test-Path $activeRuleFile)) {
    throw "Không tìm thấy rules\rulepack-active.txt trong: $srcPath"
}
$ruleVersion = (Get-Content $activeRuleFile -Raw).Trim()
$ruleBinSrc = Join-Path $srcPath "rules\history\rulepack-$ruleVersion.bin"
if (-not (Test-Path $ruleBinSrc)) {
    throw "Không tìm thấy tệp rulepack: $ruleBinSrc"
}

$base = $BaseUrl.TrimEnd("/")
$nowIso = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ssK")

# 1. Tạo file .zip phát hành
$zipName = "MinicheckXML-v$AppVersion.zip"
$releasesDir = Join-Path $repoRoot "releases"
New-Item -ItemType Directory -Force -Path $releasesDir | Out-Null
$zipPath = Join-Path $releasesDir $zipName
if (Test-Path $zipPath) { Remove-Item -Force $zipPath }

Compress-Archive -Path $srcPath -DestinationPath $zipPath -CompressionLevel Optimal
$zipItem = Get-Item $zipPath
$zipSha = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLower()

# 2. Đồng bộ thư mục rules/
$rulesHistoryDir = Join-Path $repoRoot "rules\history"
New-Item -ItemType Directory -Force -Path $rulesHistoryDir | Out-Null
Copy-Item -Force (Join-Path $srcPath "rules\dev-public.key") (Join-Path $repoRoot "rules\dev-public.key")
Copy-Item -Force $activeRuleFile (Join-Path $repoRoot "rules\rulepack-active.txt")
$ruleBinName = "rulepack-$ruleVersion.bin"
$ruleBinDst = Join-Path $rulesHistoryDir $ruleBinName
Copy-Item -Force $ruleBinSrc $ruleBinDst

$rpItem = Get-Item $ruleBinDst
$rpSha = (Get-FileHash -Path $ruleBinDst -Algorithm SHA256).Hash.ToLower()

# 3. Ghi SHA256SUMS.txt
$sums = @(
    "$zipSha  releases/$zipName"
    "$rpSha  rules/history/$ruleBinName"
)
[System.IO.File]::WriteAllText(
    (Join-Path $releasesDir "SHA256SUMS.txt"),
    ($sums -join "`n") + "`n",
    [System.Text.UTF8Encoding]::new($false)
)

# 4. Ghi latest-app.json
if ([string]::IsNullOrWhiteSpace($AppNotes)) {
    $AppNotes = "Phiên bản MinicheckXML $AppVersion kèm bộ quy tắc rà soát XML BHYT $ruleVersion."
}
$appManifest = [ordered]@{
    version     = $AppVersion
    url         = "$base/releases/$zipName"
    filename    = $zipName
    sha256      = $zipSha
    size_bytes  = $zipItem.Length
    min_dotnet  = "4.8"
    released_at = $nowIso
    notes       = $AppNotes
}
[System.IO.File]::WriteAllText(
    (Join-Path $repoRoot "latest-app.json"),
    ($appManifest | ConvertTo-Json -Depth 4) + "`n",
    [System.Text.UTF8Encoding]::new($false)
)

# 5. Ghi latest-rulepack.json
if ([string]::IsNullOrWhiteSpace($RulePackNotes)) {
    $RulePackNotes = "Bộ quy tắc rà soát XML BHYT phiên bản $ruleVersion (đã ký số)."
}
$rpManifest = [ordered]@{
    version        = $ruleVersion
    url            = "$base/rules/history/$ruleBinName"
    filename       = $ruleBinName
    sha256         = $rpSha
    size_bytes     = $rpItem.Length
    public_key_url = "$base/rules/dev-public.key"
    released_at    = $nowIso
    notes          = $RulePackNotes
}
[System.IO.File]::WriteAllText(
    (Join-Path $repoRoot "latest-rulepack.json"),
    ($rpManifest | ConvertTo-Json -Depth 4) + "`n",
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host "Đóng gói hoàn tất!" -ForegroundColor Green
Write-Host "  App     : $zipName ($($zipItem.Length) bytes) | SHA256: $zipSha"
Write-Host "  RulePack: $ruleBinName ($($rpItem.Length) bytes) | SHA256: $rpSha"
