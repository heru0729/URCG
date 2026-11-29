# URCG.psm1 - Entry Point
$script:UrcgVersion = '0.1.0'
$script:GeneratorsDir = Join-Path $PSScriptRoot 'Generators'
$script:CoreDir = Join-Path $PSScriptRoot 'Core'

Get-ChildItem -Path $script:GeneratorsDir -Filter '*.ps1' -ErrorAction SilentlyContinue |
    ForEach-Object { . $_.FullName }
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

    $Args = @($Rest | ForEach-Object { [string]$_ })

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
        ''          { Show-UrcgMenu; return }
        default {
            Write-Error "Unknown command: $Command. Run 'urcg --help'."
        }
    }
}

function Show-UrcgHelp {
    @"
URCG - Universal Random Content Generator v$script:UrcgVersion

Usage:
  urcg                 Open interactive menu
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

function Show-UrcgMenu {
    $commands = @(
        @{ Name = 'number';    Desc = 'Random integers' }
        @{ Name = 'uuid';      Desc = 'UUIDs' }
        @{ Name = 'password';  Desc = 'Passwords' }
        @{ Name = 'color';     Desc = 'HEX/RGB colors' }
        @{ Name = 'id';        Desc = 'Alphanumeric IDs' }
        @{ Name = 'dice';      Desc = 'Dice rolls' }
        @{ Name = 'coin';      Desc = 'Coin toss' }
        @{ Name = 'json';      Desc = 'Dummy JSON' }
        @{ Name = 'urlgen';    Desc = 'URL generator' }
        @{ Name = 'update';    Desc = 'Check for updates' }
        @{ Name = 'uninstall'; Desc = 'Uninstall URCG' }
        @{ Name = 'exit';      Desc = 'Exit menu' }
    )

    $selected = 0
    while ($true) {
        Clear-Host
        Write-Host "URCG Interactive Menu" -ForegroundColor Cyan
        Write-Host "UP/DOWN: navigate  Enter: select  Q: quit`n"
        for ($i = 0; $i -lt $commands.Count; $i++) {
            if ($i -eq $selected) {
                Write-Host "  > $($commands[$i].Name) - $($commands[$i].Desc)" -ForegroundColor Green
            } else {
                Write-Host "    $($commands[$i].Name) - $($commands[$i].Desc)"
            }
        }

        $key = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
        switch ($key.VirtualKeyCode) {
            38 { if ($selected -gt 0) { $selected-- } }
            40 { if ($selected -lt $commands.Count - 1) { $selected++ } }
            13 {
                $cmd = $commands[$selected].Name
                if ($cmd -eq 'exit') { return }
                Clear-Host
                Write-Host "Selected: $cmd" -ForegroundColor Cyan
                Write-Host "Enter options (e.g., --count 5), or press Enter for defaults:"
                $optLine = Read-Host
                if ($optLine) { $optArgs = $optLine -split '\s+' } else { $optArgs = @() }
                & urcg $cmd @optArgs
                Write-Host "`nPress any key to continue..."
                $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
            }
            81 { return }
        }
    }
}
