$ErrorActionPreference = "Continue"

function Get-UiDump {
    adb shell uiautomator dump /sdcard/uiauto.xml 2>&1 | Out-Null
    adb pull /sdcard/uiauto.xml "$env:TEMP\uiauto.xml" 2>&1 | Out-Null
    if (-not (Test-Path "$env:TEMP\uiauto.xml")) { return $null }
    return [xml](Get-Content "$env:TEMP\uiauto.xml")
}

function Find-Node($xml, [string]$text) {
    if ($null -eq $xml) { return $null }
    $n = $xml.SelectNodes("//node[@text='$text']")
    if ($n.Count -gt 0) { return $n[0] }
    return $null
}

function Tap-Node($node) {
    if ($null -eq $node) { return $false }
    $b = $node.bounds
    if ($b -match '\[(\d+),(\d+)\]\[(\d+),(\d+)\]') {
        $cx = [int](([int]$matches[1] + [int]$matches[3]) / 2)
        $cy = [int](([int]$matches[2] + [int]$matches[4]) / 2)
        adb shell input tap $cx $cy | Out-Null
        return $true
    }
    return $false
}

for ($i = 1; $i -le 8; $i++) {
    $ui = Get-UiDump

    # Parade reached?
    if (Find-Node $ui "Happy National Heroes Day!") {
        Write-Output "PARADE_REACHED after $($i-1) extra heroes"
        break
    }

    $play = Find-Node $ui "Play"
    if ($null -eq $play) {
        Write-Output "NO_PLAY_BUTTON_FOUND at iteration $i"
        break
    }
    Tap-Node $play | Out-Null
    Start-Sleep -Seconds 4

    # Advance to the last page.
    for ($p = 1; $p -le 4; $p++) {
        $ui2 = Get-UiDump
        $next = Find-Node $ui2 "Next"
        if ($null -ne $next) {
            Tap-Node $next | Out-Null
            Start-Sleep -Milliseconds 1800
        } else {
            break
        }
    }

    Start-Sleep -Seconds 1
    $ui3 = Get-UiDump
    $badge = Find-Node $ui3 "Get Badge"
    if ($null -ne $badge) {
        Tap-Node $badge | Out-Null
        Start-Sleep -Seconds 3
    } else {
        Write-Output "NO_GET_BADGE at iteration $i"
    }

    $ui4 = Get-UiDump
    $collect = Find-Node $ui4 "See My Badges"
    if ($null -ne $collect) {
        Tap-Node $collect | Out-Null
        Start-Sleep -Seconds 3
    } else {
        Write-Output "NO_COLLECT_BUTTON at iteration $i"
    }

    $ui5 = Get-UiDump
    $earned = $ui5.SelectNodes("//node[@text]") | ForEach-Object { $_.text } |
        Where-Object { $_ -match "^\d of 7 earned$" }
    Write-Output "iteration $i -> $earned"
}
