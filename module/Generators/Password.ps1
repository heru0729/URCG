# Password generator using CSPRNG
function Invoke-UrcgPassword {
    param(
        [int]$length = 16,
        [int]$count = 1,
        [switch]$unique
    )
    if ($length -lt 4) { Write-Error "--length must be >= 4"; return }

    $lower = 'abcdefghijklmnopqrstuvwxyz'
    $upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    $digit = '0123456789'
    $symbol = '!@#$%^&*()-_=+[]{};:,.<>?'
    $all = $lower + $upper + $digit + $symbol

    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $results = [System.Collections.Generic.List[string]]::new()
    $seen = @{}
    $maxAttempts = $count * 100
    $attempts = 0

    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique passwords"; return
        }
        $buf = New-Object byte[] $length
        $rng.GetBytes($buf)
        $chars = for ($i = 0; $i -lt $length; $i++) {
            $all[$buf[$i] % $all.Length]
        }
        $pw = -join $chars
        if ($unique -and $seen.ContainsKey($pw)) { continue }
        $seen[$pw] = $true
        $results.Add($pw)
    }
    $rng.Dispose()
    return $results
}
