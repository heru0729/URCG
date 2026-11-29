# Alphanumeric ID using CSPRNG
function Invoke-UrcgId {
    param(
        [int]$length = 8,
        [int]$count = 1,
        [switch]$unique
    )
    $chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $results = [System.Collections.Generic.List[string]]::new()
    $seen = @{}
    $maxAttempts = $count * 100
    $attempts = 0

    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique IDs"; return
        }
        $buf = New-Object byte[] $length
        $rng.GetBytes($buf)
        $charsOut = for ($i = 0; $i -lt $length; $i++) { $chars[$buf[$i] % $chars.Length] }
        $id = -join $charsOut
        if ($unique -and $seen.ContainsKey($id)) { continue }
        $seen[$id] = $true
        $results.Add($id)
    }
    $rng.Dispose()
    return $results
}
