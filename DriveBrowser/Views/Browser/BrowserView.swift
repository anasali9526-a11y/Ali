import SwiftUI
import SwiftData
import WebKit

struct BrowserView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @Environment(\.modelContext) private var modelContext
    @StateObject private var browser = BrowserController()
    @State private var showTabs = false
    @State private var showBookmarks = false
    @State private var showHistory = false
    @State private var showFind = false
    @State private var showPaywall = false
    @State private var sharePayload: SharePayload?

    var body: some View {
        VStack(spacing: 0) {
            if !appModel.isBrowserFullscreen {
                addressBar
                progressBar
                if showFind { findBar }
                tabStrip
            }

            ZStack(alignment: .top) {
                WebViewContainer(webView: browser.currentWebView)
                    .id(browser.selectedTabID)

                if let notice = browser.drmNotice {
                    DRMBanner(notice: notice)
                        .padding(12)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !appModel.isBrowserFullscreen {
                toolbar
            }
        }
        .automotiveBackground()
        .onChange(of: appModel.pendingURLToOpen) { _, url in
            guard let url else { return }
            browser.load(url)
            recordHistory(title: url.host ?? "Site", url: url)
            appModel.pendingURLToOpen = nil
        }
        .sheet(isPresented: $showTabs) { TabsSheet(browser: browser) }
        .sheet(isPresented: $showBookmarks) {
            BookmarksSheet { url in
                browser.load(url)
                showBookmarks = false
            }
        }
        .sheet(isPresented: $showHistory) {
            HistorySheet { url in
                browser.load(url)
                showHistory = false
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .sheet(item: $sharePayload) { payload in
            ActivityView(items: [payload.url])
        }
        .statusBarHidden(appModel.isBrowserFullscreen)
    }

    private var addressBar: some View {
        HStack(spacing: 10) {
            TextField("browser.address", text: $browser.addressText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.webSearch)
                .submitLabel(.go)
                .onSubmit {
                    browser.submitAddress(searchEngine: appModel.searchEngine)
                    if let url = browser.selectedTab.url {
                        recordHistory(title: browser.selectedTab.title, url: url)
                        recordSession(host: url.host)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .glassCard(cornerRadius: 16)

            Button {
                if !browser.addTab(isPro: purchaseManager.isPro) {
                    showPaywall = true
                }
            } label: {
                Image(systemName: "plus")
                    .foregroundStyle(AutomotiveTheme.accent)
                    .padding(10)
                    .glassCard(cornerRadius: 14)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var findBar: some View {
        HStack {
            TextField("browser.find", text: $browser.findText)
                .textInputAutocapitalization(.never)
                .padding(10)
                .glassCard(cornerRadius: 12)
            Button("browser.findAction") { browser.findInPage() }
                .buttonStyle(.borderedProminent)
                .tint(AutomotiveTheme.accent)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }

    private var progressBar: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(AutomotiveTheme.accent)
                .frame(width: geo.size.width * browser.selectedTab.estimatedProgress, height: 2)
                .opacity(browser.selectedTab.isLoading ? 1 : 0)
        }
        .frame(height: 2)
        .padding(.horizontal, 12)
    }

    private var tabStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(browser.tabs) { tab in
                    HStack(spacing: 6) {
                        Button { browser.selectTab(tab.id) } label: {
                            Text(tab.title)
                                .font(.caption)
                                .lineLimit(1)
                                .foregroundStyle(tab.id == browser.selectedTabID ? AutomotiveTheme.accent : AutomotiveTheme.textSecondary)
                        }
                        if browser.tabs.count > 1 {
                            Button { browser.closeTab(tab.id) } label: {
                                Image(systemName: "xmark")
                                    .font(.caption2)
                                    .foregroundStyle(AutomotiveTheme.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .glassCard(cornerRadius: 12)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
    }

    private var toolbar: some View {
        HStack(spacing: 14) {
            tool("chevron.backward", disabled: !browser.selectedTab.canGoBack) { browser.goBack() }
            tool("chevron.forward", disabled: !browser.selectedTab.canGoForward) { browser.goForward() }
            tool("arrow.clockwise") { browser.reload() }
            tool("book") { showBookmarks = true }
            tool("clock.arrow.circlepath") { showHistory = true }
            tool("magnifyingglass") { showFind.toggle() }
            tool(browser.usesDesktopMode ? "desktopcomputer" : "iphone") {
                if !browser.toggleDesktopMode(isPro: purchaseManager.isPro) {
                    showPaywall = true
                }
            }
            tool("square.and.arrow.up") {
                if let url = browser.lastShareURL ?? browser.selectedTab.url {
                    sharePayload = SharePayload(url: url)
                }
            }
            tool("square.on.square") { showTabs = true }
            tool(appModel.isBrowserFullscreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right") {
                withAnimation { appModel.isBrowserFullscreen.toggle() }
            }
            tool("bookmark") { bookmarkCurrent() }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
    }

    private func tool(_ system: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: system)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(disabled ? AutomotiveTheme.textSecondary.opacity(0.35) : AutomotiveTheme.textPrimary)
                .frame(maxWidth: .infinity)
        }
        .disabled(disabled)
        .buttonStyle(.plain)
    }

    private func bookmarkCurrent() {
        guard let url = browser.selectedTab.url else { return }
        modelContext.insert(BookmarkItem(title: browser.selectedTab.title, url: url))
        try? modelContext.save()
    }

    private func recordHistory(title: String, url: URL) {
        modelContext.insert(BrowserHistoryEntry(title: title, url: url))
        try? modelContext.save()
    }

    private func recordSession(host: String?) {
        guard let host else { return }
        modelContext.insert(SavedSessionHint(host: host))
        try? modelContext.save()
    }
}

struct SharePayload: Identifiable {
    let id = UUID()
    let url: URL
}

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct WebViewContainer: UIViewRepresentable {
    let webView: WKWebView
    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct DRMBanner: View {
    let notice: DRMCapability.Notice
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LocalizedStringKey(notice.titleKey)).font(.subheadline.weight(.semibold))
            Text(LocalizedStringKey(notice.messageKey)).font(.caption).foregroundStyle(AutomotiveTheme.textSecondary)
        }
        .foregroundStyle(AutomotiveTheme.textPrimary)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 16)
    }
}

struct TabsSheet: View {
    @ObservedObject var browser: BrowserController
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                ForEach(browser.tabs) { tab in
                    Button {
                        browser.selectTab(tab.id)
                        dismiss()
                    } label: {
                        VStack(alignment: .leading) {
                            Text(tab.title)
                            Text(tab.url?.absoluteString ?? "about:blank").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet { browser.closeTab(browser.tabs[index].id) }
                }
            }
            .navigationTitle("browser.tabs")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

struct BookmarksSheet: View {
    @Query(sort: \BookmarkItem.sortOrder) private var bookmarks: [BookmarkItem]
    @Environment(\.modelContext) private var modelContext
    var onOpen: (URL) -> Void
    var body: some View {
        NavigationStack {
            List {
                ForEach(bookmarks) { item in
                    Button {
                        if let url = item.url { onOpen(url) }
                    } label: {
                        VStack(alignment: .leading) {
                            Text(item.title)
                            Text(item.urlString).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { offsets in offsets.map { bookmarks[$0] }.forEach(modelContext.delete) }
            }
            .navigationTitle("browser.bookmarks")
        }
    }
}

struct HistorySheet: View {
    @Query(sort: \BrowserHistoryEntry.visitedAt, order: .reverse) private var history: [BrowserHistoryEntry]
    @Environment(\.modelContext) private var modelContext
    var onOpen: (URL) -> Void
    var body: some View {
        NavigationStack {
            List {
                ForEach(history) { item in
                    Button {
                        if let url = item.url { onOpen(url) }
                    } label: {
                        VStack(alignment: .leading) {
                            Text(item.title)
                            Text(item.urlString).font(.caption).foregroundStyle(.secondary)
                            Text(item.visitedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { offsets in offsets.map { history[$0] }.forEach(modelContext.delete) }
            }
            .navigationTitle("browser.history")
            .toolbar {
                ToolbarItem(placement: .destructiveAction) {
                    Button("Clear") { history.forEach(modelContext.delete) }
                }
            }
        }
    }
}
