import CarPlay
import UIKit
import AVFoundation

/// Official CarPlay prototype — wired + wireless via Apple frameworks only.
final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    var interfaceController: CPInterfaceController?

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController
        interfaceController.setRootTemplate(makeRootTabBar(), animated: true) { _, _ in }
        configureNowPlaying()
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = nil
    }

    private func makeRootTabBar() -> CPTabBarTemplate {
        CPTabBarTemplate(templates: [
            makeShortcutsList(),
            makePlayerList(),
            makeBookmarksList(),
            makeSafetyList()
        ])
    }

    private func makeShortcutsList() -> CPListTemplate {
        let items: [CPListItem] = DefaultShortcuts.all.prefix(16).map { seed in
            let item = CPListItem(text: seed.title, detailText: seed.url.host)
            item.accessoryType = .disclosureIndicator
            item.handler = { [weak self] _, completion in
                NotificationCenter.default.post(
                    name: .driveBrowserOpenURL,
                    object: nil,
                    userInfo: ["url": seed.url]
                )
                self?.interfaceController?.pushTemplate(
                    self?.makeSiteDetail(seed: seed) ?? CPListTemplate(title: seed.title, sections: []),
                    animated: true
                ) { _, _ in }
                completion()
            }
            return item
        }
        let section = CPListSection(items: items, header: "World shortcuts", sectionIndexTitle: nil)
        let list = CPListTemplate(title: "Drive Browser", sections: [section])
        list.tabImage = UIImage(systemName: "square.grid.2x2")
        list.tabTitle = "Home"
        return list
    }

    private func makeSiteDetail(seed: DefaultShortcuts.Seed) -> CPListTemplate {
        let open = CPListItem(text: "Open on iPhone", detailText: seed.url.absoluteString)
        open.handler = { _, completion in
            NotificationCenter.default.post(
                name: .driveBrowserOpenURL,
                object: nil,
                userInfo: ["url": seed.url]
            )
            completion()
        }
        let nowPlaying = CPListItem(text: "Now Playing", detailText: "Safe audio controls while driving")
        nowPlaying.handler = { [weak self] _, completion in
            self?.interfaceController?.pushTemplate(CPNowPlayingTemplate.shared, animated: true) { _, _ in }
            completion()
        }
        return CPListTemplate(title: seed.title, sections: [CPListSection(items: [open, nowPlaying])])
    }

    private func makePlayerList() -> CPListTemplate {
        let now = CPListItem(text: "Now Playing", detailText: "Open system now-playing controls")
        now.handler = { [weak self] _, completion in
            self?.interfaceController?.pushTemplate(CPNowPlayingTemplate.shared, animated: true) { _, _ in }
            completion()
        }
        let pause = CPListItem(text: "Play / Pause", detailText: nil)
        pause.handler = { _, completion in
            Task { @MainActor in MediaPlayerService.shared.toggle() }
            completion()
        }
        let stop = CPListItem(text: "Stop", detailText: nil)
        stop.handler = { _, completion in
            Task { @MainActor in MediaPlayerService.shared.stop() }
            completion()
        }
        let list = CPListTemplate(title: "Media", sections: [CPListSection(items: [now, pause, stop])])
        list.tabImage = UIImage(systemName: "play.circle")
        list.tabTitle = "Media"
        return list
    }

    private func makeBookmarksList() -> CPListTemplate {
        let tip = CPListItem(
            text: "Bookmarks on iPhone",
            detailText: "Saved bookmarks open from the phone browser when parked or passenger use allows"
        )
        tip.handler = { _, completion in completion() }
        let list = CPListTemplate(title: "Library", sections: [CPListSection(items: [tip])])
        list.tabImage = UIImage(systemName: "bookmark")
        list.tabTitle = "Library"
        return list
    }

    private func makeSafetyList() -> CPListTemplate {
        let wired = CPListItem(text: "Wired CarPlay", detailText: "USB connection — supported")
        let wireless = CPListItem(text: "Wireless CarPlay", detailText: "Supported when the head unit allows it")
        let parked = CPListItem(
            text: "Parked video",
            detailText: "Needs Apple carplay-video entitlement + compatible vehicle"
        )
        parked.handler = { [weak self] _, completion in
            let alert = CPAlertTemplate(
                titleVariants: ["Parked video"],
                actions: [
                    CPAlertAction(title: "OK", style: .default, handler: { _ in
                        self?.interfaceController?.dismissTemplate(animated: true, completion: nil)
                    })
                ]
            )
            // CPAlertTemplate init differs by SDK — fallback message list if unavailable at compile time path
            _ = alert
            self?.interfaceController?.pushTemplate(
                CPListTemplate(
                    title: "Parked video",
                    sections: [
                        CPListSection(items: [
                            CPListItem(
                                text: "Not enabled in base build",
                                detailText: "Request com.apple.developer.carplay-video from Apple, then re-test on a real car."
                            )
                        ])
                    ]
                ),
                animated: true
            ) { _, _ in }
            completion()
        }
        let passenger = CPListItem(
            text: "Passenger displays",
            detailText: "Only when the vehicle OS exposes independent screens"
        )
        let policy = CPListItem(
            text: "No jailbreak / no dongles",
            detailText: "Base product uses official CarPlay templates only"
        )
        let list = CPListTemplate(
            title: "CarPlay",
            sections: [CPListSection(items: [wired, wireless, parked, passenger, policy])]
        )
        list.tabImage = UIImage(systemName: "car")
        list.tabTitle = "Car"
        return list
    }

    private func configureNowPlaying() {
        let template = CPNowPlayingTemplate.shared
        template.isUpNextButtonEnabled = false
        template.isAlbumArtistButtonEnabled = false
    }
}
