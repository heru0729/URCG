# URL generator with random segment
function Invoke-UrcgUrlgen {
    param(
        [string]$template = "",
        [string]$length = "",
        [string]$charset = "",
        [string]$count = "",
        [switch]$unique
    )

    # Interactive prompts if not provided
    if (-not $template) {
        Write-Host "URL template (must contain {rand}):" -ForegroundColor Cyan
        Write-Host "  Example: https://example.com/{rand}" -ForegroundColor DarkGray
        $template = Read-Host
        if (-not $template) { Write-Error "Template is required"; return }
    }
    if ($template -notmatch '\{rand\}') {
        Write-Error "--template must contain {rand} placeholder"; return
    }

    if (-not $length) {
        Write-Host "Random segment length [6]:" -ForegroundColor Cyan
        $length = Read-Host
        if (-not $length) { $length = "6" }
    }
    $length = [int]$length

    if (-not $charset) {
        Write-Host "Charset [alnum] (alnum/alpha/digit/hex/custom):" -ForegroundColor Cyan
        $charset = Read-Host
        if (-not $charset) { $charset = "alnum" }
    }

    if (-not $count) {
        Write-Host "Count [1]:" -ForegroundColor Cyan
        $count = Read-Host
        if (-not $count) { $count = "1" }
    }
    $count = [int]$count

    if ($length -lt 1) { Write-Error "--length must be >= 1"; return }

    $chars = switch ($charset.ToLower()) {
        'alnum'  { 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789' }
        'alpha'  { 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz' }
        'digit'  { '0123456789' }
        'hex'    { '0123456789abcdef' }
        default  { $charset }
    }
    if (-not $chars) { Write-Error "Invalid --charset"; return }

    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $results = [System.Collections.Generic.List[string]]::new()
    $seen = @{}
    $maxAttempts = $count * 200
    $attempts = 0

    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique URLs"
            $rng.Dispose(); return
        }

        $buf = New-Object byte[] $length
        $rng.GetBytes($buf)
        $rand = -join (0..($length - 1) | ForEach-Object { $chars[$buf[$_] % $chars.Length] })
        $url = $template -replace '\{rand\}', $rand

        if ($unique -and $seen.ContainsKey($url)) { continue }
        $seen[$url] = $true
        $results.Add($url)
    }
    $rng.Dispose()
    return $results
}
