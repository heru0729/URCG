# Dummy JSON user data
function Invoke-UrcgJson {
    param(
        [int]$count = 1,
        [switch]$unique
    )
    $firstNames = @('Alice','Bob','Carol','Dave','Eve','Frank','Grace','Heidi','Ivan','Judy')
    $lastNames  = @('Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis')
    $domains    = @('example.com','test.org','mail.net')
    $cities     = @('Tokyo','Osaka','New York','London','Paris','Berlin','Sydney')

    $rng = [System.Random]::new()
    $results = [System.Collections.Generic.List[string]]::new()
    $seen = @{}
    $maxAttempts = $count * 100
    $attempts = 0

    while ($results.Count -lt $count) {
        if ($attempts++ -gt $maxAttempts) {
            Write-Error "Cannot generate $count unique JSON records"; return
        }
        $first = $firstNames[$rng.Next($firstNames.Length)]
        $last  = $lastNames[$rng.Next($lastNames.Length)]
        $user  = $first.ToLower() + '.' + $last.ToLower() + $rng.Next(1, 1000)
        $obj = [ordered]@{
            id       = $rng.Next(1, 100000)
            name     = "$first $last"
            username = $user
            email    = "$user@$($domains[$rng.Next($domains.Length)])"
            age      = $rng.Next(18, 81)
            city     = $cities[$rng.Next($cities.Length)]
        }
        $json = $obj | ConvertTo-Json -Compress
        if ($unique -and $seen.ContainsKey($json)) { continue }
        $seen[$json] = $true
        $results.Add($json)
    }
    return $results
}
