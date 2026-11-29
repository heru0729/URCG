# URL generator with random segment
function Invoke-UrcgUrlgen {
    param(
        [string]$template = "https://gofile.io/d/{rand}",
        [int]$length = 6,
        [string]$charset = "alnum",
        [int]$count = 1,
        [switch]$unique
    )

    if ($length -lt 1) { Write-Error "--length must be >= 1"; return }
    if ($template -notmatch '\{rand\}') {
        Write-Error "--template must contain {rand} placeholder"; return
    }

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
