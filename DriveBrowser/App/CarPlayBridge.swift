import Foundation
import SwiftUI
import Combine

/// Bridges CarPlay list taps into the iPhone UI safely.
@MainActor
final class CarPlayBridge: ObservableObject {
    static let shared = CarPlayBridge()

    private var openURLObserver: NSObjectProtocol?
    private weak var appModel: AppModel?

    func bind(appModel: AppModel) {
        self.appModel = appModel
        guard openURLObserver == nil else { return }
        openURLObserver = NotificationCenter.default.addObserver(
            forName: .driveBrowserOpenURL,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let url = note.userInfo?["url"] as? URL else { return }
            Task { @MainActor in
                self?.appModel?.openInBrowser(url)
            }
        }
    }
}
