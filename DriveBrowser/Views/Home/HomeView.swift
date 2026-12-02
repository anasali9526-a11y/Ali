import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SiteShortcut.sortOrder) private var shortcuts: [SiteShortcut]

    @State private var showAddShortcut = false
    @State private var showPaywall = false
    @State private var editing = false

    private let columns = [GridItem(.adaptive(minimum: 88), spacing: 16)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    BrandMark()
                        .padding(.top, 8)

                    entitlementChip

                    Text("home.shortcuts")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AutomotiveTheme.textPrimary)

                    if editing {
                        List {
                            ForEach(shortcuts) { shortcut in
                                HStack(spacing: 12) {
                                    ShortcutIconView(shortcut: shortcut)
                                    Text(shortcut.title)
                                        .foregroundStyle(AutomotiveTheme.textPrimary)
                                    Spacer()
                                }
                                .listRowBackground(Color.clear)
                            }
                            .onMove(perform: moveShortcuts)
                            .onDelete(perform: deleteShortcuts)
                        }
                        .listStyle(.plain)
                        .scrollDisabled(true)
                        .frame(minHeight: CGFloat(max(shortcuts.count, 1)) * 72)
                        .environment(\.editMode, .constant(.active))
                    } else {
                        LazyVGrid(columns: columns, spacing: 18) {
                            ForEach(shortcuts) { shortcut in
                                ShortcutTile(shortcut: shortcut, editing: false) {
                                    if let url = shortcut.url {
                                        appModel.openInBrowser(url)
                                    }
                                } onDelete: {}

                            }

                            Button {
                                if FeatureGate.canAddShortcut(currentCount: shortcuts.count, isPro: purchaseManager.isPro) {
                                    showAddShortcut = true
                                } else {
                                    showPaywall = true
                                }
                            } label: {
                                VStack(spacing: 10) {
                                    ZStack {
                                        Circle()
                                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                                            .foregroundStyle(AutomotiveTheme.glassStroke)
                                            .frame(width: 56, height: 56)
                                        Image(systemName: "plus")
                                            .foregroundStyle(AutomotiveTheme.accent)
                                    }
                                    Text("home.addShortcut")
                                        .font(.caption)
                                        .foregroundStyle(AutomotiveTheme.textSecondary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
            .automotiveBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(editing ? "Done" : "Edit") {
                        editing.toggle()
                    }
                }
            }
            .sheet(isPresented: $showAddShortcut) {
                AddShortcutSheet()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onAppear(perform: seedShortcutsIfNeeded)
        }
    }

    private var entitlementChip: some View {
        HStack {
            Image(systemName: purchaseManager.isPro ? "crown.fill" : "sparkles")
            Text(purchaseManager.isPro ? "entitlement.pro" : "entitlement.free")
            Spacer()
            if !purchaseManager.isPro {
                NavigationLink {
                    PaywallView()
                } label: {
                    Text("entitlement.upgrade")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(AutomotiveTheme.accent.opacity(0.2), in: Capsule())
                }
            }
        }
        .foregroundStyle(AutomotiveTheme.textPrimary)
        .padding(14)
        .glassCard(cornerRadius: 18)
    }

    private func seedShortcutsIfNeeded() {
        guard shortcuts.isEmpty else { return }
        for (index, seed) in DefaultShortcuts.all.enumerated() {
            let item = SiteShortcut(
                title: seed.title,
                url: seed.url,
                symbolName: seed.symbol,
                accentHex: seed.accentHex,
                sortOrder: index,
                isBuiltIn: true
            )
            modelContext.insert(item)
        }
        try? modelContext.save()
    }

    private func moveShortcuts(from source: IndexSet, to destination: Int) {
        var ordered = shortcuts
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, item) in ordered.enumerated() {
            item.sortOrder = index
        }
        try? modelContext.save()
    }

    private func deleteShortcuts(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(shortcuts[index])
        }
        try? modelContext.save()
    }
}

struct ShortcutTile: View {
    let shortcut: SiteShortcut
    let editing: Bool
    let onOpen: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(spacing: 10) {
                ZStack(alignment: .topTrailing) {
                    ShortcutIconView(shortcut: shortcut)
                    if editing {
                        Button(role: .destructive, action: onDelete) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(AutomotiveTheme.danger)
                                .background(Circle().fill(.black.opacity(0.6)))
                        }
                        .offset(x: 6, y: -6)
                    }
                }
                Text(shortcut.title)
                    .font(.caption)
                    .foregroundStyle(AutomotiveTheme.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct ShortcutIconView: View {
    let shortcut: SiteShortcut

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: shortcut.accentHex).opacity(0.25))
                .frame(width: 56, height: 56)
            if let url = shortcut.url, let favicon = DefaultShortcuts.faviconURL(for: url) {
                AsyncImage(url: favicon) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFit().frame(width: 28, height: 28)
                    default:
                        Image(systemName: shortcut.symbolName)
                            .foregroundStyle(Color(hex: shortcut.accentHex))
                    }
                }
            } else {
                Image(systemName: shortcut.symbolName)
                    .foregroundStyle(Color(hex: shortcut.accentHex))
            }
        }
    }
}

struct AddShortcutSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SiteShortcut.sortOrder) private var shortcuts: [SiteShortcut]

    @State private var title = ""
    @State private var urlText = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("shortcut.title", text: $title)
                TextField("shortcut.url", text: $urlText)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
            }
            .navigationTitle("home.addShortcut")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || URL(string: normalizedURL) == nil)
                }
            }
        }
    }

    private var normalizedURL: String {
        let t = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("http://") || t.hasPrefix("https://") { return t }
        return "https://\(t)"
    }

    private func save() {
        guard let url = URL(string: normalizedURL) else { return }
        let item = SiteShortcut(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            url: url,
            symbolName: "globe",
            accentHex: "4FC3F7",
            sortOrder: (shortcuts.last?.sortOrder ?? 0) + 1,
            isBuiltIn: false
        )
        modelContext.insert(item)
        try? modelContext.save()
        dismiss()
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: Double
        switch cleaned.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8) & 0xFF) / 255
            b = Double(int & 0xFF) / 255
        default:
            r = 0.3; g = 0.3; b = 0.35
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}
