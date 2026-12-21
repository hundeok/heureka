# HEUREKA — Pass 13: Real Device, Store Compliance & TestFlight Beta #1 Report

> **Pass**: Pass 13 (Store Distribution & Beta Launch)
> **Date**: 2026-12-21
> **Status**: ✅ Complete & Uploaded to App Store Connect / TestFlight (`** EXPORT SUCCEEDED **`)

---

## 1. App Store Connect & Release Metadata

| Field | Value |
| :--- | :--- |
| **App Name** | `HEUREKA: Idea Sky` |
| **Bundle Identifier** | `com.heureka.heureka` |
| **Apple ID** | `6849515806` |
| **SKU** | `heureka-ios-001` |
| **Developer Team** | `Hundeok Cho` (`S4P788X68K`) |
| **Version / Build** | `1.0.0` (Build `1`) |
| **Live Backend** | Seoul (`ap-northeast-2`) Supabase (`gdgukbsomzavajjhdmkg`) via compile-time `--dart-define` Publishable Key |
| **Archive / IPA Size** | `Runner.xcarchive` (`182.2 MB`) → `heureka.ipa` (`25.2 MB`) |

---

## 2. Store Compliance & Packaging Deliverables

1. **Apple Privacy Manifest (`ios/Runner/PrivacyInfo.xcprivacy`)**
   - Declares `NSPrivacyTracking: false`, empty `NSPrivacyCollectedDataTypes`, and Required Reason API codes (`CA92.1` UserDefaults, `C617.1` FileTimestamp, `E174.1` DiskSpace) registered cleanly in `Runner` Xcode `Resources` build phase.
2. **Export Compliance & Display Name (`ios/Runner/Info.plist`)**
   - Added `ITSAppUsesNonExemptEncryption = false` so TestFlight builds process directly without manual compliance holds.
   - Updated `CFBundleDisplayName` to `HEUREKA` and bumped `pubspec.yaml` to `1.0.0+1`.
3. **One-Command Signed Release & TestFlight Upload (`ios/ExportOptions.plist`, `tool/build_ios_release.sh`)**
   - Automates signed Release IPA builds (`./tool/build_ios_release.sh`) and direct App Store Connect uploads (`./tool/build_ios_release.sh --upload`) with Seoul Supabase `--dart-define` flags baked in.
4. **Android Native PNG Poster Share Parity**
   - Added `android/app/src/main/res/xml/file_paths.xml`, registered `androidx.core.content.FileProvider` in `AndroidManifest.xml`, and wired `Intent.ACTION_SEND` image sharing in `MainActivity.kt` so Android matches iOS's Shareable Sky Poster Card experience.

---

## 3. Verification Results

| Check | Result |
| :--- | :--- |
| **`plutil -lint`** (`Info.plist`, `PrivacyInfo.xcprivacy`, `ExportOptions.plist`, `project.pbxproj`) | **OK (4/4)** |
| **Release `Runner.app` bundle check** | `PrivacyInfo.xcprivacy` (`1,028 B`), `HEUREKA`, `1.0.0`, `1`, `ITSAppUsesNonExemptEncryption = false` verified |
| **Signed Release Archive & IPA** (`bash tool/build_ios_release.sh`) | `✓ Built build/ios/archive/Runner.xcarchive (182.2MB)` · `✓ Built IPA to build/ios/ipa (25.2MB)` |
| **App Store Connect / TestFlight Upload** (`xcodebuild -exportArchive`) | **`Uploaded Runner` · `** EXPORT SUCCEEDED **`** (0 errors, SPI & compliance validated) |

---

## 4. Operational Notes for Future Uploads
- Apple noted two **April 2027** future minimum bumps: `IPHONEOS_DEPLOYMENT_TARGET >= 15.0` and `iOS 27 SDK`. Safe to bump `IPHONEOS_DEPLOYMENT_TARGET` to `15.0` before next major release.
- Increment `pubspec.yaml` build number (`1.0.0+2`, `1.0.0+3`, …) before subsequent `./tool/build_ios_release.sh --upload` runs.
