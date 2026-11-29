# URCG Installer
$ErrorActionPreference = 'Stop'

$BaseUrl     = 'https://URCG.f5.si'
$InstallRoot = Join-Path $env:LOCALAPPDATA 'URCG'
$ModuleDir   = Join-Path $InstallRoot 'module'

Write-Host "URCG Installer" -ForegroundColor Cyan
Write-Host "Install location: $InstallRoot"

# 1. version.json 取得（接続確認も兼ねる）
try {
    $ver = Invoke-RestMethod -Uri "$BaseUrl/version.json" -UseBasicParsing
} catch {
    Write-Error "Cannot reach $BaseUrl. Check your network connection.`n$($_.Exception.Message)"
    return
}

Write-Host "Latest version: $($ver.version)"

# 2. 既存インストール確認
if (Test-Path $ModuleDir) {
    Write-Host "Existing installation found. Updating..." -ForegroundColor Yellow
    Remove-Item $ModuleDir -Recurse -Force
}

# 3. モジュールファイルダウンロード
New-Item -ItemType Directory -Path $ModuleDir -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $ModuleDir 'Generators') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $ModuleDir 'Core') -Force | Out-Null

$files = @(
    @{ Path = 'URCG.psd1'; Url = "$BaseUrl/module/URCG.psd1" },
    @{ Path = 'URCG.psm1'; Url = "$BaseUrl/module/URCG.psm1" },
    @{ Path = 'Core\Maintenance.ps1'; Url = "$BaseUrl/module/Core/Maintenance.ps1" }
)
foreach ($f in $files) {
    $dest = Join-Path $ModuleDir $f.Path
    Invoke-WebRequest -Uri $f.Url -OutFile $dest -UseBasicParsing
    Write-Host "  Downloaded: $($f.Path)"
}

$genNames = @('Number.ps1', 'Uuid.ps1', 'Password.ps1', 'Color.ps1', 'Id.ps1', 'Dice.ps1', 'Coin.ps1', 'Json.ps1', 'UrlGen.ps1')
foreach ($g in $genNames) {
    $dest = Join-Path $ModuleDir "Generators\$g"
    Invoke-WebRequest -Uri "$BaseUrl/module/Generators/$g" -OutFile $dest -UseBasicParsing
    Write-Host "  Downloaded: Generators/$g"
}

# 4. 自動インポート設定（$PROFILE → urcg.cmd の順でフォールバック）
$marker     = '# >>> URCG auto-import >>>'
$endMarker  = '# <<< URCG auto-import <<<'
$importLine = "Import-Module '$ModuleDir\URCG.psd1' -ErrorAction SilentlyContinue"
$cmdPath    = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\urcg.cmd'

$profileOk = $false
try {
    $profileDir = Split-Path $PROFILE -Parent
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }
    if (-not (Test-Path $PROFILE)) {
        New-Item -ItemType File -Path $PROFILE -Force | Out-Null
    }
    $profileContent = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue
    if ($profileContent -notmatch [regex]::Escape($marker)) {
        Add-Content -Path $PROFILE -Value "`n$marker`n$importLine`n$endMarker"
        Write-Host "Added auto-import to `$PROFILE"
    } else {
        Write-Host "`$PROFILE already configured"
    }
    $profileOk = $true
} catch {
    Write-Host "Warning: could not configure `$PROFILE. Falling back to urcg.cmd" -ForegroundColor Yellow
}

# フォールバック：$PROFILE が使えない、または念のため urcg.cmd も用意
if (-not $profileOk -or -not (Test-Path $cmdPath)) {
    try {
        $wrapper = @"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Import-Module '$ModuleDir\URCG.psd1'; urcg %*"
"@
        $wrapper | Out-File -FilePath $cmdPath -Encoding ASCII -Force
        Write-Host "Created command wrapper: $cmdPath"
    } catch {
        Write-Error "Failed to create urcg.cmd fallback: $($_.Exception.Message)"
    }
}

Write-Host ""
Write-Host "URCG v$($ver.version) installed successfully!" -ForegroundColor Green
Write-Host "If 'urcg' is not recognized, open a new PowerShell window."
