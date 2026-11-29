# Coin toss (Heads / Tails)
function Invoke-UrcgCoin {
    param(
        [int]$count = 1,
        [switch]$unique
    )
    $rng = [System.Random]::new()
    $results = [System.Collections.Generic.List[string]]::new()
    $seen = @{}
    $maxAttempts = $count * 100
    $attempts = 0

    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique coin tosses (max 2 unique)"; return
        }
        $v = if ($rng.Next(2) -eq 0) { 'Heads' } else { 'Tails' }
        if ($unique -and $seen.ContainsKey($v)) { continue }
        $seen[$v] = $true
        $results.Add($v)
    }
    return $results
}
