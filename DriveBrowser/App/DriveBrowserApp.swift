import SwiftUI
import SwiftData

@main
struct DriveBrowserApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appModel = AppModel()
    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var mediaPlayer = MediaPlayerService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appModel)
                .environmentObject(purchaseManager)
                .environmentObject(mediaPlayer)
                .preferredColorScheme(appModel.appearance.colorScheme)
                .environment(\.layoutDirection, appModel.language == .arabic ? .rightToLeft : .leftToRight)
                .environment(\.locale, appModel.language.locale)
                .task {
                    CarPlayBridge.shared.bind(appModel: appModel)
                    await purchaseManager.loadProducts()
                    await purchaseManager.refreshEntitlements()
                    appModel.bootstrapIfNeeded()
                }
        }
        .modelContainer(for: [
            BrowserHistoryEntry.self,
            BookmarkItem.self,
            SiteShortcut.self,
            SavedSessionHint.self
        ])
    }
}
