# URL generator with optional validation
function Invoke-UrcgUrlgen {
    param(
        [string]$template = "https://gofile.io/d/{rand}",
        [int]$length = 6,
        [string]$charset = "alnum",
        [int]$count = 1,
        [switch]$unique,
        [string]$validate = ""
    )

    if ($length -lt 1) { Write-Error "--length must be >= 1"; return }
    if ($template -notmatch '\{rand\}') {
        Write-Error "--template must contain {rand} placeholder"; return
    }

    # Resolve charset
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
            Write-Error "Cannot generate $count URLs (unique/validate too restrictive)"
            $rng.Dispose(); return
        }

        # Generate random segment
        $buf = New-Object byte[] $length
        $rng.GetBytes($buf)
        $rand = -join (0..($length - 1) | ForEach-Object { $chars[$buf[$_] % $chars.Length] })
        $url = $template -replace '\{rand\}', $rand

        if ($unique -and $seen.ContainsKey($url)) { continue }

        # Validation
        if ($validate) {
            $ok = $false
            switch ($validate.ToLower()) {
                'gofile' {
                    $contentId = $rand
                    $retry = 0
                    while ($retry -lt 3) {
                        try {
                            $resp = Invoke-RestMethod -Uri "https://api.gofile.io/contents/$contentId" `
                                        -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
                            if ($resp.status -eq 'ok') { $ok = $true }
                            else { $ok = $false }
                            break
                        } catch {
                            $code = $_.Exception.Response.StatusCode.value__
                            if ($code -eq 429) {
                                Start-Sleep -Seconds 3
                                $retry++
                                continue
                            } else {
                                $ok = $false
                                break
                            }
                        }
                    }
                    if ($retry -ge 3) {
                        Write-Warning "Rate limited for $contentId, skipping validation"
                    }
                }
                'http' {
                    try {
                        $resp = Invoke-WebRequest -Uri $url -Method Head -MaximumRedirection 0 `
                                    -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
                        $ok = ($resp.StatusCode -ge 200 -and $resp.StatusCode -lt 400)
                    } catch {
                        $code = $_.Exception.Response.StatusCode.value__
                        $ok = ($code -ge 200 -and $code -lt 400)
                    }
                }
                default {
                    Write-Error "Unknown --validate type: $validate"
                    $rng.Dispose(); return
                }
            }
            if (-not $ok) { continue }
        }

        $seen[$url] = $true
        $results.Add($url)
    }
    $rng.Dispose()
    return $results
}
