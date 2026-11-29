function Show-UrcgMenu {
    $banner = @"
______________.      ___________`   ________________,.                          "viiiiiiiiv~                   ~|iiiiiiiii=`
                                     iic@BBBBBN{iii.     `iinXMBNS]ii`   iicXBBBBBBiiii)4BBBB@7!                !iKBBB5i*!-'-"?BBBG+           .i3BBB0Li+_''^<iBBBu
                                        BBBBBB"               gB`           `$BBBBB<       :MBBBBO            !zBBBBY!          @BBB'        `iNBBBK?           BBBQ
                                       !BBBBBN               -Bd           .BBBBBB         'BBBBB]         <RBBBBx             HBBp       -eBBBBD"             BBB_
                                       NBBBBB^               @B`           qBBBBB!         ;BBBBB<       'bBBBBN_              HBB`      lBBBBB?               BBR
                                      ^BBBBBN               'Bm           `$BBBBBB          NBBBBg       =BBBBB8                /i?     .NBBBBB^                **-
                                      BBBBBB_               &B`           mBBBBB!        `$BBBB[       rBBBBBQ                        'BBBBBB_
                                     ^BBBBBM               .BE           `$BBBBBN       `iBBBNi'       _BBBBBB.                        BBBBBB|
                                     NBBBBB_               `$B`           qBBBBBGiiiii3N#ui*`          BBBBBB]                        ZBBBBBN
                                    ^BBBBBM               `$B5           `$BBBBBB+++/inBBBBf!          !BBBBBB                         BBBBBB"         )@BBBBBBBBBBMK
                                    QBBBBB_               OB            KBBBBB!      wBBBBB=         RBBBBB&                        ^BBBBBB              _BBBBBO
                                   ,BBBBBB               ^Bc           `$BBBBBB       !BBBBBB         BBBBBB3                        vBBBBBB              @BBBBB`
                                   ABBBBBM              .BE            pBBBBB!       =BBBBBB         RBBBBBo                oe_     'BBBBBB             'BBBBB9
                                   6BBBBBN             "B5            `$BBBBBB        <BBBBBN         _BBBBBB              `NBB       &BBBBB_            HBBBBB
                                   _BBBBBBr          ^uBv             qBBBBB<        <BBBBQ          *BBBBBA            `BBB{        OBBBBB.          .BBBBBS
                                    iBBBBBB@i?=!=|i]BB(`             .BBBBBB         *BBBBBM           :SBBBB@<         `BBBB          vNBBBBi`        #BBBBB
                                     `iOBBBBBBBBBB&L=            gBBBBBBBBBBBBBk      4BBBBBBBN!         `i{NBBBHliiiiTGBZi|             "iGBBB@xiiii7SB$ci_
                                          ,!!!",                                         ````                  -"!!!",                        ."!!!"^`
"@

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
        Write-Host $banner -ForegroundColor Cyan
        Write-Host ""
        Write-Host "URCG Interactive Menu - v$script:UrcgVersion" -ForegroundColor Yellow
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
