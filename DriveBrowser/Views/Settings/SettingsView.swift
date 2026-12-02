import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var purchaseManager: PurchaseManager

    var body: some View {
        NavigationStack {
            List {
                Section("settings.general") {
                    Picker("settings.appearance", selection: Binding(
                        get: { appModel.appearance },
                        set: { appModel.appearance = $0 }
                    )) {
                        ForEach(AppAppearance.allCases) { mode in
                            Text(mode.titleKey).tag(mode)
                        }
                    }
                    Picker("settings.language", selection: Binding(
                        get: { appModel.language },
                        set: { appModel.language = $0 }
                    )) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.titleKey).tag(lang)
                        }
                    }
                    Picker("settings.searchEngine", selection: Binding(
                        get: { appModel.searchEngine },
                        set: { appModel.searchEngine = $0 }
                    )) {
                        ForEach(SearchEngine.allCases) { engine in
                            Text(engine.title).tag(engine)
                        }
                    }
                }

                Section("settings.subscription") {
                    Text(purchaseManager.isPro ? "entitlement.pro" : "entitlement.free")
                    NavigationLink("settings.manageSubscription") { PaywallView() }
                    Button("settings.restore") {
                        Task { await purchaseManager.restore() }
                    }
                }

                Section("settings.data") {
                    NavigationLink("sessions.title") { SessionsView() }
                }

                Section("settings.carplay") {
                    Text("settings.carplayBody")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    NavigationLink("settings.carplayDocs") { CarPlayInfoView() }
                }

                Section("settings.legal") {
                    NavigationLink("legal.privacy.title") { PrivacyPolicyView() }
                    NavigationLink("legal.terms.title") { TermsOfUseView() }
                }

                Section("settings.about") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                    Text("settings.trademark")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("settings.noMacNote")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .automotiveBackground()
            .navigationTitle("tab.settings")
        }
    }
}

struct CarPlayInfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("carplay.infoTitle").font(.title2.weight(.bold))
                Text("carplay.infoBody").foregroundStyle(AutomotiveTheme.textSecondary)
                Text("carplay.videoPolicy").foregroundStyle(AutomotiveTheme.textSecondary)
                Text("carplay.buildWithoutMac").foregroundStyle(AutomotiveTheme.textSecondary)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .automotiveBackground()
        .navigationTitle("settings.carplayDocs")
    }
}
