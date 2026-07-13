import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: AppStorage
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedTab: MainTab = .tonight

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                ipadLayout
            } else {
                phoneLayout
            }
        }
        .preferredColorScheme(.dark)
        .overlay(alignment: .top) {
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
    }

    private var phoneLayout: some View {
        ZStack(alignment: .top) {
            AppBackgroundView()

            VStack(spacing: 0) {
                tabContent(for: selectedTab)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                CustomTabBar(selected: $selectedTab)
            }
        }
    }

    private var ipadLayout: some View {
        NavigationSplitView {
            List {
                ForEach(MainTab.allCases, id: \.self) { tab in
                    Button {
                        FeedbackManager.lightTap()
                        selectedTab = tab
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: tab.icon)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(selectedTab == tab ? Color("AppAccent") : Color("AppTextSecondary"))
                                .frame(width: 28)
                            Text(tab.title)
                                .font(.body.weight(selectedTab == tab ? .semibold : .regular))
                                .foregroundStyle(Color("AppTextPrimary"))
                            Spacer()
                            if selectedTab == tab {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color("AppPrimary"))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(
                        selectedTab == tab
                            ? Color("AppPrimary").opacity(0.18)
                            : Color.clear
                    )
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            .background {
                AppBackgroundView()
            }
            .navigationTitle("Tonight")
            .appNavigationChrome()
        } detail: {
            ZStack {
                AppBackgroundView()
                tabContent(for: selectedTab)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private func tabContent(for tab: MainTab) -> some View {
        switch tab {
        case .tonight:
            HomeView(selectedTab: $selectedTab)
        case .dinners:
            RecipesView()
        case .week:
            NavigationStack {
                MealPlanView()
            }
        case .shop:
            GroceryOrganizerView()
        case .more:
            SettingsView()
        }
    }
}
