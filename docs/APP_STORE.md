# App Store preparation — Drive Browser

## App Privacy
Declare:
- Product Interaction (browsing history stored on-device)
- Purchases (StoreKit)
- Optionally User Content if users import media files

No tracking SDKs are bundled in this source.

## Review notes (suggested)
- Browser uses system WebKit.
- Media playback is AVFoundation for user-provided URLs/files.
- IPTV is limited to playlists the user supplies from authorized sources.
- CarPlay uses public templates; video-on-car requires additional Apple entitlement if/when approved.
- Third-party site names/icons are navigation shortcuts; trademarks belong to their owners.

## Capabilities to enable in Developer Portal
1. Associated App ID capabilities: CarPlay Audio (Video later).
2. In-App Purchase.
3. App Groups: `group.net.vorqia.drivebrowser` (optional shared container).

## Products in App Store Connect
Create the three product IDs matching `Products.storekit`.

## Assets still required before submit
- 1024×1024 App Icon (slot present in Assets).
- Screenshots: 6.7", 6.1", iPad if supporting.
- Privacy policy URL + Support URL.
- Arabic + English App Store text.

## Rejection risks to avoid
- Claiming full Netflix/DRM unlock inside WebView.
- Shipping pirate IPTV lists.
- CarPlay video without entitlement.
- Misleading “works on every car screen while driving” marketing.
