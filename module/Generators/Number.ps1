# Random integers using standard PRNG
function Invoke-UrcgNumber {
    param(
        [int]$min = 0,
        [int]$max = 100,
        [int]$count = 1,
        [switch]$unique
    )
    if ($min -ge $max) { Write-Error "--min must be less than --max"; return }

    $rng = [System.Random]::new()
    $results = [System.Collections.Generic.List[int]]::new()
    $seen = @{}

    $maxAttempts = $count * 100
    $attempts = 0
    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique values in this range (range too small)"
            return
        }
        $v = $rng.Next($min, $max + 1)
        if ($unique -and $seen.ContainsKey($v)) { continue }
        $seen[$v] = $true
        $results.Add($v)
    }

    return $results
}