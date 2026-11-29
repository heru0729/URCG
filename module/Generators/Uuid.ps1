# UUID using CSPRNG (guid::NewGuid uses secure random internally)
function Invoke-UrcgUuid {
    param([int]$count = 1)
    $results = for ($i = 0; $i -lt $count; $i++) {
        [guid]::NewGuid().ToString()
    }
    return $results
}