import SwiftUI

struct CookingLogView: View {
    @EnvironmentObject private var store: AppStorage

    private var groupedEntries: [(String, [CookingLogEntry])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        let grouped = Dictionary(grouping: store.cookingLog) { entry in
            formatter.string(from: entry.cookedAt)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    var body: some View {
        ZStack {
            AppBackgroundView()
            ScrollView {
                if store.cookingLog.isEmpty {
                    EmptyStatePanel(
                        icon: "book.closed.fill",
                        title: "No sessions yet",
                        message: "Finish Cooking Mode on a recipe to log your sessions here."
                    )
                    .padding(.top, 40)
                } else {
                    LazyVStack(alignment: .leading, spacing: 18) {
                        StatsSummaryCard(metrics: [
                            (value: "\(store.cookingLog.count)", label: "Sessions", icon: "flame.fill"),
                            (value: "\(uniqueRecipes)", label: "Dinners", icon: "fork.knife"),
                            (value: "\(store.streakDays)", label: "Streak", icon: "calendar")
                        ])

                        ForEach(groupedEntries, id: \.0) { date, entries in
                            VStack(alignment: .leading, spacing: 10) {
                                SectionHeaderBar(title: date, trailing: "\(entries.count)")
                                ForEach(entries) { entry in
                                    CookingLogCell(entry: entry)
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Cooking Log")
            .navigationBarTitleDisplayMode(.inline)
            .appNavigationChrome()
        }
    }

    private var uniqueRecipes: Int {
        Set(store.cookingLog.map(\.recipeID)).count
    }
}
