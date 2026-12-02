import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    BrandMark()
                    Text("paywall.headline")
                        .font(.title.weight(.bold))
                        .foregroundStyle(AutomotiveTheme.textPrimary)
                    Text("paywall.subtitle")
                        .foregroundStyle(AutomotiveTheme.textSecondary)

                    featureRow("paywall.f1")
                    featureRow("paywall.f2")
                    featureRow("paywall.f3")

                    VStack(spacing: 12) {
                        productButton(id: DriveProductID.monthly, fallback: "Monthly")
                        productButton(id: DriveProductID.yearly, fallback: "Yearly")
                        productButton(id: DriveProductID.lifetime, fallback: "Lifetime")
                    }

                    Button("settings.restore") {
                        Task { await purchaseManager.restore() }
                    }
                    .frame(maxWidth: .infinity)

                    if let error = purchaseManager.lastError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(AutomotiveTheme.danger)
                    }

                    Text("paywall.legal")
                        .font(.caption2)
                        .foregroundStyle(AutomotiveTheme.textSecondary)
                }
                .padding(20)
            }
            .automotiveBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .overlay {
                if purchaseManager.isLoading {
                    ProgressView().scaleEffect(1.2)
                }
            }
        }
    }

    private func featureRow(_ key: LocalizedStringKey) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(AutomotiveTheme.accent)
            Text(key)
                .foregroundStyle(AutomotiveTheme.textPrimary)
        }
    }

    @ViewBuilder
    private func productButton(id: String, fallback: String) -> some View {
        let product = purchaseManager.product(for: id)
        Button {
            if let product {
                Task { await purchaseManager.purchase(product) }
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product?.displayName ?? fallback)
                        .font(.headline)
                    Text(product?.description ?? "Pro")
                        .font(.caption)
                        .foregroundStyle(AutomotiveTheme.textSecondary)
                }
                Spacer()
                Text(product?.displayPrice ?? "—")
                    .font(.headline.monospacedDigit())
            }
            .foregroundStyle(AutomotiveTheme.textPrimary)
            .padding(16)
            .glassCard(cornerRadius: 18)
        }
        .buttonStyle(.plain)
        .disabled(product == nil || purchaseManager.isLoading)
    }
}
