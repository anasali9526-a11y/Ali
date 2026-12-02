import SwiftUI

enum AutomotiveTheme {
    static let backgroundTop = Color(red: 0.05, green: 0.07, blue: 0.10)
    static let backgroundBottom = Color(red: 0.08, green: 0.10, blue: 0.14)
    static let glassFill = Color.white.opacity(0.08)
    static let glassStroke = Color.white.opacity(0.16)
    static let accent = Color(red: 0.20, green: 0.72, blue: 0.95)
    static let accentSecondary = Color(red: 0.98, green: 0.55, blue: 0.20)
    static let danger = Color(red: 0.95, green: 0.30, blue: 0.32)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.72)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(AutomotiveTheme.glassStroke, lineWidth: 1)
                    )
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }

    func automotiveBackground() -> some View {
        background(AutomotiveTheme.backgroundGradient.ignoresSafeArea())
    }
}

struct BrandMark: View {
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 8 : 12) {
            ZStack {
                RoundedRectangle(cornerRadius: compact ? 10 : 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [AutomotiveTheme.accent, AutomotiveTheme.accentSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: compact ? 32 : 44, height: compact ? 32 : 44)
                Image(systemName: "car.side")
                    .font(.system(size: compact ? 14 : 18, weight: .bold))
                    .foregroundStyle(.black.opacity(0.85))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Drive Browser")
                    .font(.system(size: compact ? 18 : 26, weight: .bold, design: .rounded))
                    .foregroundStyle(AutomotiveTheme.textPrimary)
                if !compact {
                    Text("home.tagline")
                        .font(.footnote)
                        .foregroundStyle(AutomotiveTheme.textSecondary)
                }
            }
        }
    }
}
