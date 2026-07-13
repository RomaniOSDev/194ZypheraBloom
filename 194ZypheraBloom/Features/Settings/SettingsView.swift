import StoreKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStorage
    @State private var showResetAlert = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    StatsSummaryCard(metrics: [
                        (value: "\(store.recipes.count)", label: "Dinners", icon: "fork.knife"),
                        (value: "\(store.streakDays)", label: "Streak", icon: "flame.fill"),
                        (value: "\(store.cookingLog.count)", label: "Cooked", icon: "checkmark.seal.fill")
                    ])

                    HomeWeeklyBloomWidget(
                        bloom: store.weeklyBloomScore,
                        prepWindow: WeeklyBloomScore.prepWindowLabel(for: store.tonightRecipe())
                    )

                    SectionHeaderBar(title: "Tools")

                    NavigationLink {
                        DishTimerView()
                    } label: {
                        SettingsListCell(icon: "timer", title: "Prep Timers")
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        PantryView()
                    } label: {
                        SettingsListCell(icon: "archivebox.fill", title: "Pantry Staples")
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        CookingLogView()
                    } label: {
                        SettingsListCell(icon: "book.closed.fill", title: "Cook History")
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        AchievementsView()
                    } label: {
                        SettingsListCell(icon: "star.circle.fill", title: "Milestones")
                    }
                    .buttonStyle(.plain)

                    SectionHeaderBar(title: "App")

                    Button {
                        FeedbackManager.lightTap()
                        rateApp()
                    } label: {
                        SettingsListCell(icon: "star.fill", title: "Rate Us", tint: Color("AppAccent"))
                    }
                    .buttonStyle(.plain)

                    SectionHeaderBar(title: "Legal")

                    Button {
                        FeedbackManager.lightTap()
                        openPolicy()
                    } label: {
                        SettingsListCell(icon: "hand.raised.fill", title: "Privacy")
                    }
                    .buttonStyle(.plain)

                    Button {
                        FeedbackManager.lightTap()
                        openTerms()
                    } label: {
                        SettingsListCell(icon: "doc.text.fill", title: "Terms")
                    }
                    .buttonStyle(.plain)

                    SectionHeaderBar(title: "Data")

                    Button {
                        FeedbackManager.lightTap()
                        showResetAlert = true
                    } label: {
                        SettingsListCell(icon: "trash.fill", title: "Reset All Data", tint: .red, destructive: true)
                    }
                    .buttonStyle(.plain)

                    Text("Version \(appVersion)")
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .appTabBarSafePadding()
            .background {
                AppBackgroundView()
            }
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationChrome()
            .alert("Reset All Data?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { FeedbackManager.lightTap() }
                Button("Reset", role: .destructive) { resetData() }
            } message: {
                Text("This will permanently delete dinners, shop lists, timers, and progress.")
            }
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func openPolicy() {
        if let url = URL(string: AppExternalLink.privacyPolicy.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = URL(string: AppExternalLink.termsOfService.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func resetData() {
        store.resetAllData()
        FeedbackManager.warning()
    }
}
