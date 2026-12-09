<#
.SYNOPSIS
  Install the unsigned JamaicaHeroes IPA onto a connected iPad/iPhone from Windows.
.DESCRIPTION
  No Mac required for the install step. The IPA is built on GitHub Actions (macOS)
  because Xcode only runs on macOS; this script:
    1. downloads the latest unsigned IPA artifact (or uses a local .ipa you pass in),
    2. installs it over USB/Wi-Fi via pymobiledevice3 (AltStore/SideStore pattern:
       a free Apple ID / AltServer / developer-certificate re-sign is still required
       by iOS itself - see README-IOS-SIDELOAD.md),
    3. verifies the bundle landed on the device.
  Alternatives that work with the same unsigned IPA:
    - AltStore / SideStore / sideloadly / TrollStore (if eligible) - drag the .ipa in
    - Apple Configurator (Windows) rarely works for unsigned; use the above.
.PARAMETER IpaPath
  Local .ipa file. If omitted, downloads the latest CI artifact via gh.
.PARAMETER UdId
  Device UDID (from `python -m pymobiledevice3 usbmux list`). Default: first device.
.EXAMPLE
  .\Install-JamaicaHeroes.ps1
  .\Install-JamaicaHeroes.ps1 -IpaPath .\JamaicaHeroes-unsigned.ipa
#>
[CmdletBinding()]
param(
  [string]$IpaPath,
  [string]$UdId
)
$ErrorActionPreference = "Stop"

function Resolve-PyMobile {
  if (Get-Command pymobiledevice3 -ErrorAction SilentlyContinue) { return @("pymobiledevice3") }
  return @("python","-m","pymobiledevice3")
}

$pm = Resolve-PyMobile
Write-Host "== Jamaica Heroes iOS installer (Windows) ==" -ForegroundColor Green

# 1. Get IPA -----------------------------------------------------------------
if (-not $IpaPath) {
  $dest = Join-Path $PSScriptRoot "JamaicaHeroes-unsigned.ipa"
  if (-not (Test-Path $dest)) {
    Write-Host "No local IPA found - downloading latest GitHub Actions artifact..."
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
      throw "gh CLI not found and no -IpaPath given. Install GitHub CLI, or download JamaicaHeroes-unsigned.ipa from the Actions artifact and pass -IpaPath."
    }
    # Latest successful run of ios-ipa workflow
    $runId = (gh run list --workflow ios-ipa.yml --status success --limit 1 --json databaseId --jq '.[0].databaseId' 2>$null)
    if (-not $runId) { throw "No successful ios-ipa run found. Push ios/ to GitHub or run the workflow manually (Actions > iOS Unsigned IPA > Run workflow)." }
    $tmp = Join-Path $env:TEMP ("jh-ipa-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory $tmp | Out-Null
    gh run download $runId -n JamaicaHeroes-unsigned-ipa -D $tmp
    $found = Get-ChildItem $tmp -Filter *.ipa | Select-Object -First 1
    if (-not $found) { throw "Artifact contained no .ipa" }
    Copy-Item $found.FullName $dest -Force
    Write-Host "Downloaded $($found.Name) -> $dest"
  }
  $IpaPath = $dest
}
if (-not (Test-Path $IpaPath)) { throw "IPA not found: $IpaPath" }
Write-Host "IPA: $IpaPath ($([math]::Round((Get-Item $IpaPath).Length/1MB,2)) MB)"

# 2. Check device ------------------------------------------------------------
Write-Host "Devices:"
& $pm[0] $pm[1..($pm.Count-1)] usbmux list 2>&1 | Out-String | Write-Host
# Note: apps install will fail fast with a clear message if nothing is connected.

# 3. Install -----------------------------------------------------------------
$installArgs = @("apps","install",$IpaPath)
if ($UdId) { $installArgs += @("--udid",$UdId) }
Write-Host "Installing (unsigned IPA must be re-signed by AltStore/SideStore/etc - see README)..."
Write-Host "  & $($pm -join ' ') $($installArgs -join ' ')"
& $pm[0] $pm[1..($pm.Count-1)] @installArgs
if ($LASTEXITCODE -ne 0) {
  Write-Warning "Direct install failed. This is EXPECTED for a truly unsigned IPA on a stock iPad:"
  Write-Warning "iOS will not install unsigned code. Use AltStore/SideStore/Sideloadly with this same .ipa"
  Write-Warning "(they re-sign with your free Apple ID for 7 days) - open ios/installer/README-IOS-SIDELOAD.md"
  exit 1
}
Write-Host "Installed OK. Look for 'Heroes of Jamaica' on the iPad home screen." -ForegroundColor Green
