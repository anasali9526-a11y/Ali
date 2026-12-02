import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var page = 0

    private let pages: [(icon: String, title: LocalizedStringKey, body: LocalizedStringKey)] = [
        ("car.side", "onboarding.p1.title", "onboarding.p1.body"),
        ("globe", "onboarding.p2.title", "onboarding.p2.body"),
        ("play.rectangle.fill", "onboarding.p3.title", "onboarding.p3.body"),
        ("car", "onboarding.p4.title", "onboarding.p4.body")
    ]

    var body: some View {
        ZStack {
            AutomotiveTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 28) {
                BrandMark()
                    .padding(.top, 24)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        VStack(spacing: 18) {
                            Image(systemName: item.icon)
                                .font(.system(size: 56, weight: .semibold))
                                .foregroundStyle(AutomotiveTheme.accent)
                                .symbolEffect(.pulse, options: .repeating, value: page == index)
                            Text(item.title)
                                .font(.title2.weight(.bold))
                                .foregroundStyle(AutomotiveTheme.textPrimary)
                                .multilineTextAlignment(.center)
                            Text(item.body)
                                .font(.body)
                                .foregroundStyle(AutomotiveTheme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Button {
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        isPresented = false
                    }
                } label: {
                    Text(page < pages.count - 1 ? "onboarding.next" : "onboarding.start")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AutomotiveTheme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .foregroundStyle(.black)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
    }
}
