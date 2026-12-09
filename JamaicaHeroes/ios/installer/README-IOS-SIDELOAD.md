# Jamaica Heroes — iPad install from Windows (no Mac)

## What was built
- Complete native SwiftUI iOS 17+ port in `JamaicaHeroes/ios/` (see `../IOS_PORT_IMPLEMENTATION_PLAN.md`)
- `Packages/HeroesCore` — models/roster/store (pure Swift, `swift test` on CI)
- App target `com.jamaica.heroes` (Debug: `com.jamaica.heroes.debug`), universal iPhone+iPad
- 7 JIS portraits, AppIcon, `PrivacyInfo.xcprivacy` (UserDefaults CA92.1), launch screen

## Why an IPA can't be built on this Windows PC
Xcode/`xcodebuild` only run on macOS. So the IPA is built on a free macOS GitHub
Actions runner, then installed from Windows. No Mac is needed at install time,
only for step 1 — and CI does that for you.

## Step 1 — Get the unsigned IPA (automatic, ~5 min)
```powershell
cd C:\Users\Admin\Projects\Heroes
gh workflow run ios-ipa.yml
gh run watch            # waits for the macOS build
gh run download         # or: .\JamaicaHeroes\ios\installer\Install-JamaicaHeroes.ps1  (auto-downloads)
```
Or manually: GitHub → Actions → **iOS Unsigned IPA** → Run workflow → download
artifact `JamaicaHeroes-unsigned-ipa` → unzip → `JamaicaHeroes-unsigned.ipa`.

## Step 2 — Install on iPad
**Important iOS rule:** a stock iPad refuses *unsigned* apps. The IPA is
code-signing-stripped on purpose; any sideload tool re-signs it with your
Apple ID (free personal team, 7-day expiry) or a developer certificate.

Pick one (all run on Windows):

| Tool | How | Notes |
|---|---|---|
| **AltStore / SideStore** (recommended) | Install AltServer (Windows) or SideStore on the iPad once, then drag `JamaicaHeroes-unsigned.ipa` into it | Free Apple ID, refresh every 7 days |
| **Sideloadly** | `sideloadly.io` → drag IPA + connect iPad → Start | Same free-ID signing |
| **TrollStore** | Only on specific iOS versions/devices | Permanent install, no expiry |
| **Paid Apple Developer ($99/yr)** | Re-sign with your cert in SideStore/AltStore | 1-year expiry, no weekly refresh |

Alternative one-liner (works only if the device/developer profile trusts the
bundle — e.g. a device already registered to your team):
```powershell
python -m pymobiledevice3 apps install .\JamaicaHeroes-unsigned.ipa
# or the wrapper:
.\JamaicaHeroes\ios\installer\Install-JamaicaHeroes.ps1 -IpaPath .\JamaicaHeroes-unsigned.ipa
```
Install a modern iTunes / Apple Devices driver first so USB tunnelling works:
`winget install Apple.AppleDevices` (or `pymobiledevice3 usbmux list` should show your iPad).

## Step 3 — First launch
Trust the developer profile if prompted:
iPad **Settings → General → VPN & Device Management → [your Apple ID] → Trust**.
Then open **Heroes of Jamaica**.

## Rebuild after code changes
```powershell
git add JamaicaHeroes/ios .github/workflows/ios-ipa.yml
git commit -m "ios: update"; git push
gh workflow run ios-ipa.yml; gh run watch
```
HeroesCore logic tests run first on the runner (`swift test`) — the IPA job
fails fast if roster/progress tests regress.

## Known limits of the unsigned build
- No push, no App Store, no TestFlight — sideload only until you sign with a real team.
- Free-ID installs expire after 7 days; re-drag the IPA to refresh.
- Bundle ID `com.jamaica.heroes` may collide if someone else already sideloaded it — SideStore lets you pick an alternate ID at install.
