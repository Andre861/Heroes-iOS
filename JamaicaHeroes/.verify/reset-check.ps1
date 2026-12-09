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
function Find-Desc($xml, [string]$desc) {
    if ($null -eq $xml) { return $null }
    $n = $xml.SelectNodes("//node[@content-desc='$desc']")
    if ($n.Count -gt 0) { return $n[0] }
    return $null
}
function Tap-Node($node, [string]$what) {
    if ($null -eq $node) { Write-Output "  MISSING: $what"; return $false }
    if ($node.bounds -match '\[(\d+),(\d+)\]\[(\d+),(\d+)\]') {
        $cx = [int](([int]$matches[1] + [int]$matches[3]) / 2)
        $cy = [int](([int]$matches[2] + [int]$matches[4]) / 2)
        adb shell input tap $cx $cy | Out-Null
        return $true
    }
    return $false
}
function Show-KeyTexts($xml, [string]$label) {
    Write-Output "--- $label ---"
    $xml.SelectNodes("//node[@text]") | ForEach-Object { $_.text } |
        Where-Object { $_ -match "hero stories completed|of 7 earned|of 7 heroes|Start Over|Yes, clear|Keep badges" } |
        ForEach-Object { Write-Output "  $_" }
}

# Leave the story screen
adb shell input keyevent 4 | Out-Null
Start-Sleep -Seconds 2

# Home -> Settings
$ui = Get-UiDump
Tap-Node (Find-Desc $ui "Settings") "settings gear" | Out-Null
Start-Sleep -Seconds 3

# Start Over -> confirm
$ui = Get-UiDump
Show-KeyTexts $ui "BEFORE_RESET"
Tap-Node (Find-Node $ui "Start Over") "Start Over" | Out-Null
Start-Sleep -Seconds 2

$ui = Get-UiDump
Tap-Node (Find-Node $ui "Yes, clear") "Yes, clear" | Out-Null
Start-Sleep -Seconds 3
Show-KeyTexts (Get-UiDump) "AFTER_RESET"

# Back to home, open My Badges
$ui = Get-UiDump
$back = Find-Desc $ui "Back"
if ($null -ne $back) { Tap-Node $back "back" | Out-Null } else { adb shell input keyevent 4 | Out-Null }
Start-Sleep -Seconds 3

$ui = Get-UiDump
Tap-Node (Find-Node $ui "My Badges") "My Badges" | Out-Null
Start-Sleep -Seconds 3
Show-KeyTexts (Get-UiDump) "REWARDS_AFTER_RESET"
