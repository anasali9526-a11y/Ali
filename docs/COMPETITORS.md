# Competitor / landscape notes

## Categories
1. **Sideloaded CarPlay web players** — frequently depend on jailbreak, enterprise certs, or unofficial CarPlay hosts. High policy risk; unstable across iOS updates.
2. **OEM browsers** (Tesla, some Android Automotive builds) — deep system integration unavailable to third-party App Store apps on Apple CarPlay.
3. **Official media apps** — Spotify, YouTube (limited), Podcasts: use approved CarPlay templates; video remains constrained.
4. **Dongle / box solutions** — external hardware to mirror phones; out of scope for the base Drive Browser product.

## Takeaways for Drive Browser
- Lead with a polished iPhone browser + player.
- Treat CarPlay as official templates first (prototype done in-repo).
- Be explicit about DRM and parked-video limits — competitors that hide this get removed or break.
- Monetize Pro features with StoreKit rather than gray-market unlocks.
