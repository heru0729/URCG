# Dice roll using standard PRNG
function Invoke-UrcgDice {
    param(
        [int]$sides = 6,
        [int]$count = 1,
        [switch]$unique
    )
    if ($sides -lt 2) { Write-Error "--sides must be >= 2"; return }

    $rng = [System.Random]::new()
    $results = [System.Collections.Generic.List[int]]::new()
    $seen = @{}
    $maxAttempts = $count * 100
    $attempts = 0

    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique rolls (sides too small)"; return
        }
        $v = $rng.Next(1, $sides + 1)
        if ($unique -and $seen.ContainsKey($v)) { continue }
        $seen[$v] = $true
        $results.Add($v)
    }
    return $results
}
