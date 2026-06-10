import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStorage
    @Binding var selectedTab: MainTab
    @State private var navigationPath = [Recipe]()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 20) {
                    HomeHeroBanner(
                        greeting: timeGreeting,
                        subtitle: heroSubtitle
                    )

                    StatsSummaryCard(metrics: [
                        (value: "\(store.recipes.count)", label: "Recipes", icon: "book.fill"),
                        (value: "\(store.streakDays)", label: "Streak", icon: "flame.fill"),
                        (value: "\(store.remainingGroceryCount)", label: "To Buy", icon: "cart.fill"),
                        (value: "\(unlockedBadges)", label: "Badges", icon: "star.fill"),
                        (value: "\(runningTimers.count)", label: "Timers", icon: "timer"),
                        (value: "\(store.cookingLog.count)", label: "Cooked", icon: "checkmark.seal.fill")
                    ])

                    SectionHeaderBar(title: "Quick Access")

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        HomeQuickWidget(
                            imageName: "WidgetRecipes",
                            title: "Recipes",
                            value: "\(store.recipes.count) saved"
                        ) { selectedTab = .recipes }

                        HomeQuickWidget(
                            imageName: "WidgetMealPlan",
                            title: "Meal Plan",
                            value: "\(plannedDaysCount) days set"
                        ) { selectedTab = .kitchen }

                        HomeQuickWidget(
                            imageName: "WidgetGrocery",
                            title: "Grocery",
                            value: store.groceryItems.isEmpty ? "Empty list" : "\(store.remainingGroceryCount) left"
                        ) { selectedTab = .kitchen }

                        HomeTimerQuickWidget(activeCount: runningTimers.count) {
                            selectedTab = .kitchen
                        }
                    }

                    HomeTodayMealWidget(
                        dayLabel: todayMealDay?.dayLabel ?? weekdayName,
                        mealTitle: todayMealTitle,
                        hasPlan: todayMealDay?.recipeID != nil || !(todayMealDay?.mealName.isEmpty ?? true),
                        imageName: "WidgetMealPlan"
                    ) { selectedTab = .kitchen }

                    HomeGroceryProgressWidget(
                        remaining: store.remainingGroceryCount,
                        total: store.groceryItems.count
                    ) { selectedTab = .kitchen }

                    if !runningTimers.isEmpty {
                        HomeActiveTimersWidget(
                            timers: runningTimers,
                            displayRemaining: { timer in
                                displayRemaining(for: timer)
                            },
                            action: { selectedTab = .kitchen }
                        )
                    }

                    HomeRecentRecipeWidget(
                        recipes: Array(store.recipes.prefix(6)),
                        onSelect: { recipe in
                            navigationPath.append(recipe)
                        },
                        onSeeAll: { selectedTab = .recipes }
                    )

                    HomeCookingLogWidget(entry: store.cookingLog.first) {
                        selectedTab = .settings
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .appTabBarSafePadding()
            .background {
                AppBackgroundView()
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationChrome()
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipeID: recipe.id)
            }
        }
    }

    private var timeGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Good Night"
        }
    }

    private var heroSubtitle: String {
        if store.recipes.isEmpty {
            return "Start by adding a recipe you love."
        }
        if store.remainingGroceryCount > 0 {
            return "You have \(store.remainingGroceryCount) grocery items waiting."
        }
        return "Your kitchen dashboard is ready."
    }

    private var weekdayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: Date())
    }

    private var todayMealDay: MealPlanDay? {
        let today = weekdayName
        return store.mealPlanDays.first { $0.dayLabel == today }
    }

    private var todayMealTitle: String {
        guard let day = todayMealDay else { return "" }
        if let recipeID = day.recipeID,
           let recipe = store.recipes.first(where: { $0.id == recipeID }) {
            return recipe.title
        }
        return day.mealName
    }

    private var plannedDaysCount: Int {
        store.mealPlanDays.filter { $0.recipeID != nil || !$0.mealName.isEmpty }.count
    }

    private var unlockedBadges: Int {
        store.achievementsUnlocked.count
    }

    private var runningTimers: [DishTimerItem] {
        store.activeTimers.filter { $0.isRunning && !$0.isPaused }
    }

    private func displayRemaining(for timer: DishTimerItem) -> Int {
        guard timer.isRunning, !timer.isPaused, let started = timer.startedAt else {
            return timer.remainingSeconds
        }
        let elapsed = Int(Date().timeIntervalSince(started))
        return max(0, timer.remainingSeconds - elapsed)
    }
}
