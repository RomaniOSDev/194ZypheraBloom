import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStorage
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var page = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            headline: "Grow Your Weekly Bloom",
            description: "A personal rhythm score that rewards meal planning, grocery progress, cooking sessions, and consistency.",
            style: .weeklyBloom,
            icon: "leaf.circle.fill",
            badge: "Bloom Score",
            subtitle: "Track momentum, not perfection"
        ),
        OnboardingPage(
            headline: "Cook From Weeknight Picks",
            description: "Import curated plant-forward recipes designed for busy evenings under 30 minutes.",
            style: .weeknightPicks,
            icon: "fork.knife.circle.fill",
            badge: "Weeknight Picks",
            subtitle: "Original recipes, ready to import"
        ),
        OnboardingPage(
            headline: "Prep Windows & Smart Swaps",
            description: "See when to start cooking and get ingredient swap ideas tailored to each recipe.",
            style: .prepAndSwaps,
            icon: "arrow.triangle.swap",
            badge: "Prep Guide",
            subtitle: "Less stress before dinner"
        )
    ]

    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    private var horizontalPadding: CGFloat {
        isRegularWidth ? AppLayoutMetrics.iPadHorizontalPadding : 24
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                onboardingProgressBar
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, isRegularWidth ? 28 : 20)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        onboardingPage(item, step: index + 1)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                onboardingFooter
                    .padding(.horizontal, horizontalPadding)
                    .padding(.bottom, isRegularWidth ? 48 : 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }

    private var onboardingFooter: some View {
        VStack(spacing: 20) {
            OnboardingPageIndicator(count: pages.count, current: page)

            Button(action: advance) {
                Label(
                    page < pages.count - 1 ? "Continue" : "Start My Bloom",
                    systemImage: page < pages.count - 1 ? "arrow.right" : "checkmark"
                )
                .frame(maxWidth: isRegularWidth ? 420 : .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .frame(maxWidth: .infinity)

            if page < pages.count - 1 {
                Button("Skip for now") {
                    FeedbackManager.lightTap()
                    finishOnboarding()
                }
                .font(.subheadline.bold())
                .foregroundStyle(Color("AppTextSecondary"))
            }
        }
    }

    private var onboardingProgressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color("AppSurface").opacity(0.55))
                Capsule()
                    .fill(AppDepthStyle.accentGradient)
                    .frame(width: max(12, geometry.size.width * progressFraction))
            }
        }
        .frame(height: 5)
        .overlay(
            Capsule()
                .stroke(Color("AppPrimary").opacity(0.22), lineWidth: 1)
        )
    }

    private var progressFraction: CGFloat {
        CGFloat(page + 1) / CGFloat(pages.count)
    }

    @ViewBuilder
    private func onboardingPage(_ item: OnboardingPage, step: Int) -> some View {
        if isRegularWidth {
            ipadOnboardingPage(item, step: step)
        } else {
            phoneOnboardingPage(item, step: step)
        }
    }

    private func phoneOnboardingPage(_ item: OnboardingPage, step: Int) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                OnboardingHeroPanel(
                    style: item.style,
                    icon: item.icon,
                    badge: item.badge,
                    subtitle: item.subtitle
                )

                onboardingTextCard(item: item, step: step)
                onboardingFeatureRow(for: step)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
    }

    private func ipadOnboardingPage(_ item: OnboardingPage, step: Int) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                HStack(alignment: .top, spacing: 32) {
                    OnboardingHeroPanel(
                        style: item.style,
                        icon: item.icon,
                        badge: item.badge,
                        subtitle: item.subtitle,
                        heroHeight: AppLayoutMetrics.iPadOnboardingHeroHeight
                    )
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 20) {
                        onboardingTextCard(item: item, step: step)
                        onboardingFeatureRow(for: step)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
    }

    private func onboardingTextCard(item: OnboardingPage, step: Int) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(AppDepthStyle.accentGradient)
                    .frame(width: 4, height: 22)

                Text("Step \(step) of \(pages.count)")
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppAccent"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color("AppPrimary").opacity(0.18))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(Color("AppPrimary").opacity(0.28), lineWidth: 1)
                    )

                Spacer()
            }

            Text(item.headline)
                .font(isRegularWidth ? .largeTitle.bold() : .title.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .fixedSize(horizontal: false, vertical: true)

            Text(item.description)
                .font(isRegularWidth ? .title3 : .body)
                .foregroundStyle(Color("AppTextSecondary"))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(highlighted: true, padding: isRegularWidth ? 28 : 20, elevation: .raised)
    }

    @ViewBuilder
    private func onboardingFeatureRow(for step: Int) -> some View {
        HStack(spacing: 10) {
            ForEach(featureChips(for: step), id: \.title) { chip in
                OnboardingFeatureChip(icon: chip.icon, title: chip.title)
            }
        }
    }

    private func featureChips(for step: Int) -> [(icon: String, title: String)] {
        switch step {
        case 1:
            return [
                ("chart.line.uptrend.xyaxis", "Score"),
                ("calendar", "Weekly"),
                ("flame.fill", "Streak")
            ]
        case 2:
            return [
                ("leaf.fill", "Plant-forward"),
                ("clock.fill", "Under 30m"),
                ("square.and.arrow.down", "Import")
            ]
        default:
            return [
                ("clock.badge.checkmark", "Prep Window"),
                ("arrow.triangle.swap", "Swaps"),
                ("list.bullet", "Steps")
            ]
        }
    }

    private func advance() {
        FeedbackManager.lightTap()
        if page < pages.count - 1 {
            withAnimation(.easeInOut(duration: 0.3)) {
                page += 1
            }
        } else {
            finishOnboarding()
        }
    }

    private func finishOnboarding() {
        FeedbackManager.success()
        store.hasSeenOnboarding = true
        store.recordMeaningfulActivity()
    }
}

private struct OnboardingPage {
    let headline: String
    let description: String
    let style: AppIllustrationStyle
    let icon: String
    let badge: String
    let subtitle: String
}

private struct OnboardingHeroPanel: View {
    let style: AppIllustrationStyle
    let icon: String
    let badge: String
    let subtitle: String
    var heroHeight: CGFloat = 260
    @State private var appeared = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AppFeatureIllustration(style: style, cornerRadius: 24)
                .frame(height: heroHeight)

            LinearGradient(
                colors: [
                    Color("AppPrimary").opacity(0.12),
                    Color.clear,
                    Color("AppBackground").opacity(0.94)
                ],
                startPoint: .topLeading,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color("AppPrimary").opacity(0.5), Color("AppSurface")],
                                    center: .center,
                                    startRadius: 6,
                                    endRadius: 34
                                )
                            )
                            .frame(width: 56, height: 56)
                            .overlay(
                                Circle()
                                    .stroke(AppDepthStyle.borderGradient(highlighted: true), lineWidth: 1)
                            )
                        Image(systemName: icon)
                            .font(.title2)
                            .foregroundStyle(Color("AppAccent"))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(badge)
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppAccent"))
                        Text(subtitle)
                            .font(.subheadline.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity)
        .frame(height: heroHeight)
        .appHeroFrame(cornerRadius: 24, highlighted: true)
        .scaleEffect(appeared ? 1 : 0.94)
        .opacity(appeared ? 1 : 0.7)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                appeared = true
            }
        }
    }
}

private struct OnboardingFeatureChip: View {
    let icon: String
    let title: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color("AppAccent"))
            Text(title)
                .font(.caption2.bold())
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            ZStack {
                AppDepthStyle.surfaceGradient
                AppDepthStyle.topSheen(highlighted: false)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.2), lineWidth: 1)
        )
    }
}

private struct OnboardingPageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? AnyShapeStyle(AppDepthStyle.accentGradient) : AnyShapeStyle(Color("AppSurface").opacity(0.7)))
                    .frame(width: index == current ? 28 : 8, height: 8)
                    .overlay(
                        Capsule()
                            .stroke(Color("AppPrimary").opacity(index == current ? 0.35 : 0.18), lineWidth: 1)
                    )
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: current)
            }
        }
    }
}
