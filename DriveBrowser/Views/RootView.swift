import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @AppStorage("didShowOnboarding") private var didShowOnboarding = false
    @State private var showOnboarding = false

    var body: some View {
        ZStack {
            AutomotiveTheme.backgroundGradient.ignoresSafeArea()

            Group {
                switch appModel.selectedTab {
                case .home: HomeView()
                case .browser: BrowserView()
                case .player: PlayerView()
                case .settings: SettingsView()
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !appModel.isBrowserFullscreen {
                BottomDock()
            }
        }
        .onAppear {
            if !didShowOnboarding {
                showOnboarding = true
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(isPresented: $showOnboarding)
                .onDisappear { didShowOnboarding = true }
        }
    }
}

struct BottomDock: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        HStack(spacing: 8) {
            dockButton(.home, "house.fill", "tab.home")
            dockButton(.browser, "globe", "tab.browser")
            dockButton(.player, "play.rectangle.fill", "tab.player")
            dockButton(.settings, "gearshape.fill", "tab.settings")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassCard(cornerRadius: 28)
        .padding(.horizontal, 18)
        .padding(.bottom, 8)
    }

    private func dockButton(_ tab: RootTab, _ icon: String, _ label: LocalizedStringKey) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                appModel.selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(label)
                    .font(.caption2.weight(.medium))
            }
            .foregroundStyle(appModel.selectedTab == tab ? AutomotiveTheme.accent : AutomotiveTheme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}
