import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStorage
    @State private var page = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            headline: "Discover Recipes",
            description: "Save favorites, filter by tags, and cook with step-by-step mode.",
            imageName: "WidgetRecipes",
            icon: "book.fill",
            badge: "Recipes"
        ),
        OnboardingPage(
            headline: "Plan Your Meals",
            description: "Build a weekly meal plan and generate your grocery list in one tap.",
            imageName: "WidgetMealPlan",
            icon: "calendar",
            badge: "Meal Plan"
        ),
        OnboardingPage(
            headline: "Start Cooking Today",
            description: "Track timers, pantry items, and every dish you finish in the kitchen.",
            imageName: "HomeHero",
            icon: "flame.fill",
            badge: "Kitchen"
        )
    ]

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                onboardingProgressBar
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        onboardingPage(item, step: index + 1)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                VStack(spacing: 20) {
                    OnboardingPageIndicator(count: pages.count, current: page)

                    Button(action: advance) {
                        Label(
                            page < pages.count - 1 ? "Continue" : "Get Started",
                            systemImage: page < pages.count - 1 ? "arrow.right" : "checkmark"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle())

                    if page < pages.count - 1 {
                        Button("Skip for now") {
                            FeedbackManager.lightTap()
                            finishOnboarding()
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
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

    private func onboardingPage(_ item: OnboardingPage, step: Int) -> some View {
        VStack(spacing: 28) {
            Spacer(minLength: 12)

            OnboardingHeroPanel(
                imageName: item.imageName,
                icon: item.icon,
                badge: item.badge
            )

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
                    .font(.title.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.description)
                    .font(.body)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard(highlighted: true, padding: 20, elevation: .raised)

            onboardingFeatureRow(for: step)

            Spacer(minLength: 12)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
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
                ("heart.fill", "Favorites"),
                ("tag.fill", "Tags"),
                ("flame.fill", "Cook Mode")
            ]
        case 2:
            return [
                ("calendar", "Weekly"),
                ("cart.fill", "Grocery"),
                ("arrow.triangle.2.circlepath", "Copy Week")
            ]
        default:
            return [
                ("timer", "Timers"),
                ("archivebox.fill", "Pantry"),
                ("star.fill", "Badges")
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
    let imageName: String
    let icon: String
    let badge: String
}

private struct OnboardingHeroPanel: View {
    let imageName: String
    let icon: String
    let badge: String
    @State private var appeared = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 260)
                .clipped()

            LinearGradient(
                colors: [
                    Color("AppPrimary").opacity(0.15),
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
                        Text("Your kitchen hub")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
            }
            .padding(20)
        }
        .frame(height: 260)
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
