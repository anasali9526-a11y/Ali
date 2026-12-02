import SwiftUI

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("legal.privacy.title").font(.title2.weight(.bold))
                Text("legal.privacy.body")
                    .foregroundStyle(AutomotiveTheme.textSecondary)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .automotiveBackground()
        .navigationTitle("legal.privacy.title")
    }
}

struct TermsOfUseView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("legal.terms.title").font(.title2.weight(.bold))
                Text("legal.terms.body")
                    .foregroundStyle(AutomotiveTheme.textSecondary)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .automotiveBackground()
        .navigationTitle("legal.terms.title")
    }
}

struct SessionsView: View {
    @StateObject private var sessions = SessionStore.shared

    var body: some View {
        List {
            Section {
                Button("sessions.clearAll", role: .destructive) {
                    Task { await sessions.clearAll() }
                }
            } footer: {
                Text("sessions.footer")
            }

            Section("sessions.hosts") {
                if sessions.cookieHosts.isEmpty {
                    Text("sessions.empty").foregroundStyle(.secondary)
                } else {
                    ForEach(sessions.cookieHosts, id: \.self) { host in
                        HStack {
                            Text(host)
                            Spacer()
                            Button("sessions.clear") {
                                Task { await sessions.clear(host: host) }
                            }
                            .font(.caption)
                        }
                    }
                }
            }

            if let status = sessions.statusMessage {
                Section { Text(status).font(.footnote) }
            }
        }
        .navigationTitle("sessions.title")
        .task { await sessions.refreshHosts() }
        .refreshable { await sessions.refreshHosts() }
    }
}
