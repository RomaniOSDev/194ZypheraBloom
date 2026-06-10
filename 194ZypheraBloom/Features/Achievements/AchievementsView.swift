import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var store: AppStorage

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    StatsSummaryCard(metrics: [
                        (value: "\(unlockedCount)", label: "Badges", icon: "star.fill"),
                        (value: "\(store.recipesViewed)", label: "Viewed", icon: "eye.fill"),
                        (value: "\(store.streakDays)", label: "Streak", icon: "flame.fill"),
                        (value: "\(store.favouritesAdded)", label: "Favorites", icon: "heart.fill"),
                        (value: "\(store.timersFinished)", label: "Timers", icon: "timer"),
                        (value: "\(store.listsCompleted)", label: "Lists", icon: "cart.fill")
                    ])

                    SectionHeaderBar(title: "All Badges", trailing: "\(unlockedCount)/\(AchievementDefinition.all.count)")

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(AchievementDefinition.all) { achievement in
                            AchievementGridCell(
                                achievement: achievement,
                                isUnlocked: store.achievementsUnlocked[achievement.id] != nil
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .appTabBarSafePadding()
            .background {
                AppBackgroundView()
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationChrome()
        }
        .onAppear { store.checkAchievements() }
    }

    private var unlockedCount: Int {
        AchievementDefinition.all.filter { store.achievementsUnlocked[$0.id] != nil }.count
    }
}
