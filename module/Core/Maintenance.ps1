# URCG maintenance commands: update / uninstall

function Invoke-UrcgUpdate {
    $installRoot = Join-Path $env:LOCALAPPDATA 'URCG'
    $baseUrl     = 'https://URCG.f5.si'

    Write-Host "Checking for updates..." -ForegroundColor Cyan
    try {
        $ver = Invoke-RestMethod -Uri "$baseUrl/version.json" -UseBasicParsing
    } catch {
        Write-Error "Cannot reach $baseUrl. $($_.Exception.Message)"
        return
    }

    $current = $script:UrcgVersion
    $latest  = $ver.version

    Write-Host "Current: $current"
    Write-Host "Latest : $latest"

    if ([version]$latest -le [version]$current) {
        Write-Host "Already up to date." -ForegroundColor Green
        return
    }

    Write-Host "Update available: $current -> $latest" -ForegroundColor Yellow
    $confirm = Read-Host "Update now? (Y/N)"
    if ($confirm -notmatch '^[Yy]') { Write-Host "Cancelled."; return }

    # Re-run installer
    try {
        $installer = Invoke-RestMethod -Uri "$baseUrl/install.ps1" -UseBasicParsing
        Invoke-Expression $installer
    } catch {
        Write-Error "Update failed: $($_.Exception.Message)"
    }
}

function Invoke-UrcgUninstall {
    $installRoot = Join-Path $env:LOCALAPPDATA 'URCG'
    $cmdPath     = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\urcg.cmd'
    $marker      = '# >>> URCG auto-import >>>'
    $endMarker   = '# <<< URCG auto-import <<<'

    $confirm = Read-Host "Uninstall URCG? (Y/N)"
    if ($confirm -notmatch '^[Yy]') { Write-Host "Cancelled."; return }

    # 1. Remove module directory
    if (Test-Path $installRoot) {
        Remove-Item $installRoot -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Removed: $installRoot"
    }

    # 2. Remove urcg.cmd wrapper
    if (Test-Path $cmdPath) {
        Remove-Item $cmdPath -Force -ErrorAction SilentlyContinue
        Write-Host "Removed: $cmdPath"
    }

    # 3. Remove auto-import block from $PROFILE (if present)
    if (Test-Path $PROFILE) {
        $content = Get-Content $PROFILE -Raw
        if ($content -match [regex]::Escape($marker)) {
            $pattern = [regex]::Escape($marker) + '[\s\S]*?' + [regex]::Escape($endMarker)
            $newContent = [regex]::Replace($content, $pattern, '')
            Set-Content -Path $PROFILE -Value $newContent.TrimEnd()
            Write-Host "Cleaned `$PROFILE"
        }
    }

    Write-Host "URCG has been uninstalled." -ForegroundColor Green
    Write-Host "Restart PowerShell to complete removal."
}
