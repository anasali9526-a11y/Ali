import Foundation

/// Free vs Pro limits — real gates, no fake unlocks.
enum FeatureGate {
    static let freeShortcutLimit = 12
    static let freeTabLimit = 5

    static func canAddShortcut(currentCount: Int, isPro: Bool) -> Bool {
        isPro || currentCount < freeShortcutLimit
    }

    static func canOpenTab(currentCount: Int, isPro: Bool) -> Bool {
        isPro || currentCount < freeTabLimit
    }

    static func canUseIPTV(isPro: Bool) -> Bool { isPro }
    static func canUseDesktopMode(isPro: Bool) -> Bool { isPro }
}
