import Foundation
import WebKit
import Combine

@MainActor
final class BrowserController: NSObject, ObservableObject {
    @Published var tabs: [BrowserTab] = [BrowserTab()]
    @Published var selectedTabID: UUID
    @Published var addressText: String = ""
    @Published var drmNotice: DRMCapability.Notice?
    @Published var usesDesktopMode = false
    @Published var findText = ""
    @Published var lastShareURL: URL?

    private var webViews: [UUID: WKWebView] = [:]
    private var observations: [UUID: [NSKeyValueObservation]] = [:]

    var selectedTab: BrowserTab {
        tabs.first(where: { $0.id == selectedTabID }) ?? tabs[0]
    }

    var currentWebView: WKWebView {
        webView(for: selectedTabID)
    }

    override init() {
        let first = UUID()
        tabs = [BrowserTab(id: first)]
        selectedTabID = first
        super.init()
    }

    func webView(for tabID: UUID) -> WKWebView {
        if let existing = webViews[tabID] { return existing }
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.websiteDataStore = .default()
        config.allowsAirPlayForMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.navigationDelegate = self
        webView.uiDelegate = self
        applyUserAgent(to: webView)

        observe(webView, tabID: tabID)
        webViews[tabID] = webView
        return webView
    }

    func selectTab(_ id: UUID) {
        selectedTabID = id
        addressText = tabs.first(where: { $0.id == id })?.url?.absoluteString ?? ""
        refreshDRMNotice()
    }

    @discardableResult
    func addTab(url: URL? = nil, isPro: Bool = true) -> Bool {
        guard FeatureGate.canOpenTab(currentCount: tabs.count, isPro: isPro) else { return false }
        let tab = BrowserTab(id: UUID(), url: url)
        tabs.append(tab)
        selectedTabID = tab.id
        if let url {
            load(url)
        } else {
            addressText = ""
        }
        return true
    }

    func closeTab(_ id: UUID) {
        guard tabs.count > 1 else { return }
        webViews[id]?.stopLoading()
        webViews[id] = nil
        observations[id]?.forEach { $0.invalidate() }
        observations[id] = nil
        tabs.removeAll { $0.id == id }
        if selectedTabID == id {
            selectedTabID = tabs[0].id
            addressText = tabs[0].url?.absoluteString ?? ""
        }
    }

    func load(_ url: URL) {
        drmNotice = DRMCapability.notice(for: url.host)
        updateSelectedTab { tab in
            tab.url = url
            tab.isLoading = true
        }
        addressText = url.absoluteString
        lastShareURL = url
        currentWebView.load(URLRequest(url: url))
    }

    func submitAddress(searchEngine: SearchEngine) {
        guard let url = URLRouter.resolve(input: addressText, searchEngine: searchEngine) else { return }
        load(url)
    }

    func goBack() { currentWebView.goBack() }
    func goForward() { currentWebView.goForward() }
    func reload() { currentWebView.reload() }
    func stop() { currentWebView.stopLoading() }

    func toggleDesktopMode(isPro: Bool) -> Bool {
        guard FeatureGate.canUseDesktopMode(isPro: isPro) else { return false }
        usesDesktopMode.toggle()
        for webView in webViews.values {
            applyUserAgent(to: webView)
            webView.reload()
        }
        return true
    }

    func findInPage() {
        let query = findText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        let js = "window.find(\(Self.jsString(query)), false, false, true, false, false, false);"
        currentWebView.evaluateJavaScript(js, completionHandler: nil)
    }

    private func applyUserAgent(to webView: WKWebView) {
        if usesDesktopMode {
            webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        } else {
            webView.customUserAgent = nil
        }
    }

    private static func jsString(_ value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "'", with: "\\'")
            .replacingOccurrences(of: "\"", with: "\\\"")
        return "\"\(escaped)\""
    }

    private func observe(_ webView: WKWebView, tabID: UUID) {
        let titleObs = webView.observe(\.title, options: [.new]) { [weak self] view, _ in
            Task { @MainActor in
                self?.updateTab(id: tabID) { $0.title = view.title?.isEmpty == false ? (view.title ?? "Tab") : "Tab" }
            }
        }
        let urlObs = webView.observe(\.url, options: [.new]) { [weak self] view, _ in
            Task { @MainActor in
                self?.updateTab(id: tabID) { $0.url = view.url }
                if self?.selectedTabID == tabID {
                    self?.addressText = view.url?.absoluteString ?? ""
                    self?.lastShareURL = view.url
                    self?.refreshDRMNotice()
                }
            }
        }
        let loadingObs = webView.observe(\.isLoading, options: [.new]) { [weak self] view, _ in
            Task { @MainActor in
                self?.updateTab(id: tabID) { $0.isLoading = view.isLoading }
            }
        }
        let progressObs = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
            Task { @MainActor in
                self?.updateTab(id: tabID) { $0.estimatedProgress = view.estimatedProgress }
            }
        }
        let backObs = webView.observe(\.canGoBack, options: [.new]) { [weak self] view, _ in
            Task { @MainActor in
                self?.updateTab(id: tabID) { $0.canGoBack = view.canGoBack }
            }
        }
        let forwardObs = webView.observe(\.canGoForward, options: [.new]) { [weak self] view, _ in
            Task { @MainActor in
                self?.updateTab(id: tabID) { $0.canGoForward = view.canGoForward }
            }
        }
        observations[tabID] = [titleObs, urlObs, loadingObs, progressObs, backObs, forwardObs]
    }

    private func updateSelectedTab(_ mutate: (inout BrowserTab) -> Void) {
        updateTab(id: selectedTabID, mutate)
    }

    private func updateTab(id: UUID, _ mutate: (inout BrowserTab) -> Void) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else { return }
        var tab = tabs[index]
        mutate(&tab)
        tabs[index] = tab
    }

    private func refreshDRMNotice() {
        drmNotice = DRMCapability.notice(for: selectedTab.url?.host)
    }
}

extension BrowserController: WKNavigationDelegate, WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            load(url)
        }
        return nil
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        if let url = navigationAction.request.url, URLRouter.isLikelyMediaURL(url), navigationAction.navigationType == .linkActivated {
            NotificationCenter.default.post(name: .driveBrowserPlayMedia, object: nil, userInfo: ["url": url])
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
}

extension Notification.Name {
    static let driveBrowserPlayMedia = Notification.Name("driveBrowserPlayMedia")
}
