import UIKit

/// Keeps UIKit scene wiring compatible with CarPlay's multi-scene Info.plist.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        // SwiftUI WindowGroup owns the phone UI; this delegate exists for scene role parity.
        _ = scene
        _ = session
        _ = connectionOptions
    }
}
