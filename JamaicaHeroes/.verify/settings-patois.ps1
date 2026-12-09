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
    if ($null -eq $node) { Write-Output "  (node not found)"; return $false }
    $b = $node.bounds
    if ($b -match '\[(\d+),(\d+)\]\[(\d+),(\d+)\]') {
        $cx = [int](([int]$matches[1] + [int]$matches[3]) / 2)
        $cy = [int](([int]$matches[2] + [int]$matches[4]) / 2)
        adb shell input tap $cx $cy | Out-Null
        return $true
    }
    return $false
}

function Show-Texts($xml, [string]$label) {
    $texts = $xml.SelectNodes("//node[@text]") | ForEach-Object { $_.text } |
        Where-Object { $_.Trim() -ne "" }
    Write-Output "--- $label ---"
    $texts | Select-Object -First 22 | ForEach-Object { Write-Output "  $_" }
}

# 1. Back to hero list
$ui = Get-UiDump
Tap-Node (Find-Node $ui "Back to Heroes") | Out-Null
Start-Sleep -Seconds 3

# 2. Open settings (gear has contentDescription "Settings")
$ui = Get-UiDump
$gear = $ui.SelectNodes("//node[@content-desc='Settings']")
if ($gear.Count -gt 0) {
    Tap-Node $gear[0] | Out-Null
} else {
    Write-Output "Gear not found; tapping top-right corner"
    adb shell input tap 960 115 | Out-Null
}
Start-Sleep -Seconds 3
Show-Texts (Get-UiDump) "SETTINGS"

# 3. Switch to Patois
$ui = Get-UiDump
Tap-Node (Find-Node $ui "Jamaican Patois") | Out-Null
Start-Sleep -Seconds 2
Show-Texts (Get-UiDump) "SETTINGS_AFTER_PATOIS"

# 4. Back to hero list
$ui = Get-UiDump
$back = $ui.SelectNodes("//node[@content-desc='Back']")
if ($back.Count -gt 0) { Tap-Node $back[0] | Out-Null } else { adb shell input keyevent 4 | Out-Null }
Start-Sleep -Seconds 3

# 5. Open the first hero story and read the Patois caption
$ui = Get-UiDump
Tap-Node (Find-Node $ui "Listen Again") | Out-Null
Start-Sleep -Seconds 4
Show-Texts (Get-UiDump) "STORY_IN_PATOIS"
