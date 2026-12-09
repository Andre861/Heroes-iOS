#!/usr/bin/env python3
"""Generate iOS project assets + Xcode project files. Run from anywhere."""
import json, pathlib, shutil

ROOT = pathlib.Path(__file__).resolve().parent.parent  # ios/
SRC = ROOT.parent / "shared/src/main/res/drawable-nodpi"
RES = ROOT / "JamaicaHeroes/Resources"
ASSETS = RES / "Assets.xcassets"
APP = ROOT / "JamaicaHeroes"
HEROES = ["nanny","sharpe","garvey","gordon","bogle","manley","bustamante"]

def w(p: pathlib.Path, text: str):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(text, encoding="utf-8", newline="\n")
    print("WROTE", p.relative_to(ROOT))

# ---- Info.plist ----
w(RES / "Info.plist", """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>CFBundleDevelopmentRegion</key><string>$(DEVELOPMENT_LANGUAGE)</string>
\t<key>CFBundleDisplayName</key><string>Heroes of Jamaica</string>
\t<key>CFBundleExecutable</key><string>$(EXECUTABLE_NAME)</string>
\t<key>CFBundleIdentifier</key><string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
\t<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
\t<key>CFBundleName</key><string>$(PRODUCT_NAME)</string>
\t<key>CFBundlePackageType</key><string>$(PRODUCT_BUNDLE_PACKAGE_TYPE)</string>
\t<key>CFBundleShortVersionString</key><string>$(MARKETING_VERSION)</string>
\t<key>CFBundleVersion</key><string>$(CURRENT_PROJECT_VERSION)</string>
\t<key>LSRequiresIPhoneOS</key><true/>
\t<key>UILaunchStoryboardName</key><string>LaunchScreen</string>
\t<key>UIApplicationSceneManifest</key>
\t<dict>
\t\t<key>UIApplicationSupportsMultipleScenes</key><false/>
\t\t<key>UISceneConfigurations</key>
\t\t<dict>
\t\t\t<key>UIWindowSceneSessionRoleApplication</key>
\t\t\t<array><dict>
\t\t\t\t<key>UISceneConfigurationName</key><string>Default Configuration</string>
\t\t\t\t<key>UISceneDelegateClassName</key><string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
\t\t\t</dict></array>
\t\t</dict>
\t</dict>
\t<key>UIApplicationSupportsIndirectInputEvents</key><true/>
\t<key>UISupportedInterfaceOrientations</key>
\t<array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string><string>UIInterfaceOrientationPortraitUpsideDown</string></array>
\t<key>UISupportedInterfaceOrientations~ipad</key>
\t<array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationPortraitUpsideDown</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string></array>
\t<key>UIRequiresFullScreen</key><true/>
</dict>
</plist>
""")

# LaunchScreen storyboard (SwiftUI app still needs one referenced or blank ok)
w(RES / "LaunchScreen.storyboard", """<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="32700.99.1234" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES" initialViewController="01J-lp-oVM">
    <device id="retina6_12portrait" orientation="portrait" appearance="light"/>
    <dependencies><deployment identifier="iOS"/></dependencies>
    <scenes>
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <subviews>
                            <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="Heroes of Jamaica" textAlignment="center" lineBreakMode="tailTruncation" baselineAdjustment="alignBaselines" adjustsFontSizeToFit="NO" translatesAutoresizingMaskIntoConstraints="NO" id="lbl-1">
                                <rect key="frame" x="46" y="401" width="301" height="50"/>
                                <fontDescription key="fontDescription" type="system" weight="heavy" pointSize="28"/>
                                <color key="textColor" red="0.99607843137254903" green="0.97254901960784316" blue="0.90588235294117647" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                            </label>
                        </subviews>
                        <viewLayoutGuide key="safeArea" id="6Tk-OE-BBY"/>
                        <color key="backgroundColor" red="0.10588235294117647" green="0.47843137254901963" blue="0.2392156862745098" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                        <constraints>
                            <constraint firstItem="lbl-1" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="c1"/>
                            <constraint firstItem="lbl-1" firstAttribute="centerY" secondItem="Ze5-6b-2t3" secondAttribute="centerY" id="c2"/>
                            <constraint firstItem="lbl-1" firstAttribute="leading" relation="greaterThanOrEqual" secondItem="6Tk-OE-BBY" secondAttribute="leading" constant="20" id="c3"/>
                            <constraint firstItem="lbl-1" firstAttribute="trailing" relation="lessThanOrEqual" secondItem="6Tk-OE-BBY" secondAttribute="trailing" constant="-20" id="c4"/>
                        </constraints>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
    </scenes>
</document>
""")

# ---- PrivacyInfo ----
w(APP / "App/PrivacyInfo.xcprivacy", """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>NSPrivacyTracking</key><false/>
\t<key>NSPrivacyTrackingDomains</key><array/>
\t<key>NSPrivacyCollectedDataTypes</key><array/>
\t<key>NSPrivacyAccessedAPITypes</key>
\t<array>
\t\t<dict>
\t\t\t<key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategoryUserDefaults</string>
\t\t\t<key>NSPrivacyAccessedAPITypeReasons</key><array><string>CA92.1</string></array>
\t\t</dict>
\t</array>
</dict>
</plist>
""")

# ---- Assets.xcassets ----
(ASSETS).mkdir(parents=True, exist_ok=True)
w(ASSETS / "Contents.json", json.dumps({"info":{"author":"xcode","version":1}}, indent=2))
for h in HEROES:
    d = ASSETS / f"portrait_{h}.imageset"
    d.mkdir(parents=True, exist_ok=True)
    src = SRC / f"portrait_{h}.jpg"
    if src.exists():
        shutil.copy2(src, d / f"portrait_{h}.jpg")
    w(d / "Contents.json", json.dumps({"images":[{"filename":f"portrait_{h}.jpg","idiom":"universal","scale":"1x"}],"info":{"author":"xcode","version":1}}, indent=2))

# App icon: generate 1024 from garvey portrait via PIL if available
try:
    from PIL import Image
    icon_dir = ASSETS / "AppIcon.appiconset"
    icon_dir.mkdir(parents=True, exist_ok=True)
    src_img = Image.open(SRC / "portrait_garvey.jpg").convert("RGB")
    # center-crop square, resize 1024
    side = min(src_img.size)
    l = (src_img.width-side)//2; t=(src_img.height-side)//2
    icon = src_img.crop((l,t,l+side,t+side)).resize((1024,1024), Image.LANCZOS)
    icon.save(icon_dir / "AppIcon-1024.png", optimize=True)
    sizes = [(20,2),(20,3),(29,2),(29,3),(38,2),(38,3),(40,2),(40,3),(60,2),(60,3),(68,2),(76,2),(83.5,2)]
    images=[]
    for pt,scale in sizes:
        px=int(pt*scale)
        fn=f"AppIcon-{int(pt*scale)}@{scale}x.png" if scale!=1 else f"AppIcon-{pt}.png"
        icon.resize((px,px), Image.LANCZOS).save(icon_dir/fn, optimize=True)
        images.append({"filename":fn,"idiom":"iphone" if pt<=60 else "ipad","scale":f"{scale}x","size":f"{pt}x{pt}"})
    images.append({"filename":"AppIcon-1024.png","idiom":"ios-marketing","scale":"1x","size":"1024x1024"})
    w(icon_dir/"Contents.json", json.dumps({"images":images,"info":{"author":"xcode","version":1}}, indent=2))
    print("APPICON OK")
except Exception as e:
    print("APPICON FAIL", e)
    icon_dir = ASSETS / "AppIcon.appiconset"; icon_dir.mkdir(parents=True, exist_ok=True)
    w(icon_dir/"Contents.json", json.dumps({"images":[{"idiom":"ios-marketing","scale":"1x","size":"1024x1024"}],"info":{"author":"xcode","version":1}}, indent=2))

# Color sets matching HeroTheme
COLORS = {
 "HeroGreen":(0x1B,0x7A,0x3D),"HeroGreenDark":(0x0E,0x4A,0x24),"HeroGold":(0xF2,0xB7,0x05),
 "HeroBlack":(0x14,0x11,0x0F),"HeroParchment":(0xFF,0xF8,0xE7),"HeroRed":(0xC0,0x39,0x2B),
 "HeroSky":(0x7E,0xC8,0xE3),"HeroSea":(0x2E,0x86,0xC1),"HeroClay":(0xB9,0x77,0x0E),
}
for name,(r,g,b) in COLORS.items():
    d=ASSETS/f"{name}.colorset"; d.mkdir(parents=True,exist_ok=True)
    def comp(v,alpha=1.0): return {"alpha":alpha,"blue":v[2]/255,"green":v[1]/255,"red":v[0]/255,"color-space":"srgb"}
    w(d/"Contents.json", json.dumps({"colors":[{"color":comp((r,g,b)),"idiom":"universal"},{"appearances":[{"appearance":"luminosity","value":"dark"}],"color":comp((r,g,b)),"idiom":"universal"}],"info":{"author":"xcode","version":1}},indent=2))

# Localizable.xcstrings (portrait credits)
w(RES/"Localizable.xcstrings", json.dumps({
 "sourceLanguage":"en","strings":{
  "portrait.credit.jis":{"localizations":{"en":{"stringUnit":{"state":"translated","value":"Jamaica Information Service"}}}},
  "portrait.credit.artist":{"localizations":{"en":{"stringUnit":{"state":"translated","value":"Illustrated portrait"}}}}
 },"version":"1.0"},indent=2,ensure_ascii=False))

print("ASSETS DONE")
