import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: AppStorage
    @State private var selectedTab: MainTab = .home
    @State private var showBannerDismiss = false

    var body: some View {
        ZStack(alignment: .top) {
            AppBackgroundView()

            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case .home:
                        HomeView(selectedTab: $selectedTab)
                    case .recipes:
                        RecipesView()
                    case .kitchen:
                        KitchenHubView()
                    case .achievements:
                        AchievementsView()
                    case .settings:
                        SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                CustomTabBar(selected: $selectedTab)
            }

            if let banner = store.pendingAchievementBanner {
                AchievementBannerView(achievement: banner)
                    .zIndex(10)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
                            store.dismissAchievementBanner()
                        }
                    }
            }
        }
        .preferredColorScheme(.dark)
    }
}
