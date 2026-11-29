# HEX / RGB color generator
function Invoke-UrcgColor {
    param(
        [ValidateSet('hex','rgb')]
        [string]$format = 'hex',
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
            Write-Error "Cannot generate $count unique colors"; return
        }
        $r = $rng.Next(0, 256); $g = $rng.Next(0, 256); $b = $rng.Next(0, 256)
        $v = if ($format -eq 'hex') { '#{0:X2}{1:X2}{2:X2}' -f $r, $g, $b } else { "rgb($r, $g, $b)" }
        if ($unique -and $seen.ContainsKey($v)) { continue }
        $seen[$v] = $true
        $results.Add($v)
    }
    return $results
}
