# URCG.psm1 - Entry Point
$script:UrcgVersion = '0.1.0'
$script:GeneratorsDir = Join-Path $PSScriptRoot 'Generators'
$script:CoreDir = Join-Path $PSScriptRoot 'Core'

# Auto-load generators
Get-ChildItem -Path $script:GeneratorsDir -Filter '*.ps1' -ErrorAction SilentlyContinue |
    ForEach-Object { . $_.FullName }

# Auto-load core modules
Get-ChildItem -Path $script:CoreDir -Filter '*.ps1' -ErrorAction SilentlyContinue |
    ForEach-Object { . $_.FullName }

function urcg {
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Command,

        [Parameter(ValueFromRemainingArguments = $true)]
        [object[]]$Rest
    )

    # Convert $Rest to string array (prevents {rand} from being evaluated as scriptblock)
    $Args = @($Rest | ForEach-Object { [string]$_ })

    # Parse options
    $opts = @{}
    for ($i = 0; $i -lt $Args.Count; $i++) {
        $arg = [string]$Args[$i]
        if ($arg -like '--*') {
            $key = $arg.TrimStart('-')
            $val = $true
            if ($i + 1 -lt $Args.Count) {
                $next = [string]$Args[$i + 1]
                if ($next -notlike '--*') {
                    $val = $next
                    $i++
                }
            }
            $opts[$key] = $val
        }
    }

    switch ($Command) {
        '--help'    { Show-UrcgHelp; return }
        '--version' { "urcg $script:UrcgVersion"; return }
        'number'    { return Invoke-UrcgNumber @opts }
        'uuid'      { return Invoke-UrcgUuid @opts }
        'password'  { return Invoke-UrcgPassword @opts }
        'color'     { return Invoke-UrcgColor @opts }
        'id'        { return Invoke-UrcgId @opts }
        'dice'      { return Invoke-UrcgDice @opts }
        'coin'      { return Invoke-UrcgCoin @opts }
        'json'      { return Invoke-UrcgJson @opts }
        'urlgen'    { return Invoke-UrcgUrlgen @opts }
        'update'    { return Invoke-UrcgUpdate }
        'uninstall' { return Invoke-UrcgUninstall }
        ''          { Show-UrcgHelp; return }
        default {
            Write-Error "Unknown command: $Command. Run 'urcg --help'."
        }
    }
}

function Show-UrcgHelp {
    @"
URCG - Universal Random Content Generator v$script:UrcgVersion

Usage:
  urcg <command> [options]

Commands:
  number     Generate random integers
  uuid       Generate UUIDs
  password   Generate random passwords
  color      Generate HEX/RGB colors
  id         Generate alphanumeric IDs
  dice       Roll dice
  coin       Toss a coin (Heads/Tails)
  json       Generate dummy JSON user data
  urlgen     Generate URLs with random segment
  update     Check for updates and install latest
  uninstall  Remove URCG from this machine
  --help     Show this help
  --version  Show version

Examples:
  urcg number --min 1 --max 100 --count 20
  urcg uuid --count 10
  urcg password --length 24 --count 5
  urcg urlgen --template 'https://gofile.io/d/{rand}' --length 6 --count 5
"@
}
