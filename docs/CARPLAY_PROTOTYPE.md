# CarPlay Prototype — Drive Browser

## Goal
Ship an **official** CarPlay integration prototype before expanding the product. No jailbreak. No unofficial adapters.

## What this prototype includes
- `CPTemplateApplicationScene` + `CarPlaySceneDelegate`
- Tab bar with Shortcuts / Media / Policy lists
- `CPNowPlayingTemplate` for audio-style playback while driving
- Bridge notifications to open URLs on the iPhone browser

## Entitlements
| Entitlement | Status | Notes |
|---|---|---|
| `com.apple.developer.carplay-audio` | Enabled in project | Request in Apple Developer → Identifiers → App ID |
| `com.apple.developer.carplay-video` | Commented out | Required for parked video on compatible systems; Apple approval |

## How to test on a real car
1. Open the project in Xcode on a Mac.
2. Set your Team + Bundle ID.
3. Enable **CarPlay Audio** (and later Video if approved) on the App ID.
4. Regenerate provisioning profiles.
5. Run on a physical iPhone.
6. Connect CarPlay (wired USB or wireless).
7. Confirm Shortcuts list + Now Playing controls on the head unit.

## Simulator
Xcode → I/O → External Displays → CarPlay (version dependent). Entitlement still required for device; Simulator behavior varies by Xcode version.

## Video while parked / passenger screens
Apple restricts driver-facing video while the vehicle is in motion. Parked video and independent passenger displays are **vehicle + entitlement** dependent. The base product documents these limits instead of faking them.

## Competitor snapshot (technical)
| Product / approach | Technique | Risk |
|---|---|---|
| CarTube / sideloaded webviews | Often jailbreak or enterprise sideload | App Store rejection / ToS |
| Generic “CarPlay browser” APK/IPA clones | Unofficial CarPlay stacks / dongles | Unstable, policy violations |
| Tesla / Android Automotive browsers | OEM-integrated WebView | Not transferable to Apple CarPlay |
| Official audio apps (Spotify, Podcasts) | CarPlay audio templates | Allowed pattern we follow for media |
| OEM passenger entertainment | Separate seat screens | Requires automaker partnership |

**Drive Browser position:** iPhone-first WKWebView + AVPlayer, CarPlay via public templates, honest DRM messaging, StoreKit monetization.
