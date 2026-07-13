import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStorage
    @Binding var selectedTab: MainTab
    @State private var navigationPath = [Recipe]()
    @State private var showCookingMode = false

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 20) {
                    tonightHero

                    if let recipe = tonightRecipe {
                        tonightActionCard(recipe)
                    } else {
                        emptyTonightCard
                    }

                    HomeWeeklyBloomWidget(
                        bloom: store.weeklyBloomScore,
                        prepWindow: WeeklyBloomScore.prepWindowLabel(for: tonightRecipe)
                    )

                    under20Section

                    if !runningTimers.isEmpty {
                        HomeActiveTimersWidget(
                            timers: runningTimers,
                            displayRemaining: displayRemaining(for:),
                            action: { selectedTab = .more }
                        )
                    }

                    HomeGroceryProgressWidget(
                        remaining: store.remainingGroceryCount,
                        total: store.groceryItems.count
                    ) { selectedTab = .shop }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .appTabBarSafePadding()
            .background {
                AppBackgroundView()
            }
            .navigationTitle("Tonight")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationChrome()
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipeID: recipe.id)
            }
            .fullScreenCover(isPresented: $showCookingMode) {
                if let recipe = tonightRecipe {
                    CookingModeView(recipe: recipe, portions: recipe.defaultPortions)
                        .environmentObject(store)
                }
            }
        }
    }

    private var tonightHero: some View {
        ZStack(alignment: .bottomLeading) {
            AppFeatureIllustration(style: .dashboard, cornerRadius: 22, showsIconOverlay: false)
                .frame(height: 170)

            LinearGradient(
                colors: [Color.clear, Color("AppBackground").opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(timeGreeting)
                    .font(.title2.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(heroSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
        }
        .frame(height: 170)
        .appHeroFrame(cornerRadius: 22, highlighted: true)
    }

    private func tonightActionCard(_ recipe: Recipe) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Tonight’s dinner")
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppAccent"))
                Spacer()
                MetaBadge(icon: "clock.fill", text: "\(recipe.cookTimeMinutes) min")
            }

            Text(recipe.title)
                .font(.title3.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .fixedSize(horizontal: false, vertical: true)

            Text(WeeklyBloomScore.prepWindowLabel(for: recipe))
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))

            HStack(spacing: 10) {
                Button {
                    FeedbackManager.lightTap()
                    store.startPrepTimer(for: recipe)
                } label: {
                    Label("Start Prep", systemImage: "timer")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())

                Button {
                    FeedbackManager.lightTap()
                    showCookingMode = true
                } label: {
                    Label("Cook", systemImage: "flame.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())
            }

            HStack(spacing: 10) {
                Button {
                    store.addIngredientsToGrocery(from: recipe, portions: recipe.defaultPortions)
                    FeedbackManager.success()
                    selectedTab = .shop
                } label: {
                    Label("Add to Shop", systemImage: "cart.badge.plus")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppAccent"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color("AppPrimary").opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    FeedbackManager.lightTap()
                    navigationPath.append(recipe)
                } label: {
                    Label("Open", systemImage: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color("AppSurface").opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .appCard(highlighted: true, padding: 16, elevation: .raised)
    }

    private var emptyTonightCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("No dinner set for tonight")
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Choose a dinner under 20 minutes, then start prep and build your shop list from it.")
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))
                .fixedSize(horizontal: false, vertical: true)

            Button {
                selectedTab = .dinners
            } label: {
                Text("Browse Dinners").frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())

            Button {
                selectedTab = .week
            } label: {
                Text("Assign on the Week Board").frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .appCard(padding: 16, elevation: .raised)
    }

    private var under20Section: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderBar(title: "Under 20 Minutes", trailing: "\(under20Dinners.count)")
            Text("Tap a dinner to put it on tonight’s plate.")
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))

            ForEach(under20Dinners.prefix(5)) { recipe in
                Button {
                    FeedbackManager.lightTap()
                    store.setTonightDinner(recipe)
                } label: {
                    HStack(spacing: 12) {
                        RecipeThumbnailView(title: recipe.title, size: 52, recipeID: recipe.id)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recipe.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(1)
                            Text("\(recipe.cookTimeMinutes) min")
                                .font(.caption2)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        Spacer()
                        Text("Set")
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppAccent"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color("AppPrimary").opacity(0.22))
                            .clipShape(Capsule())
                    }
                    .appCard(padding: 12)
                }
                .buttonStyle(.plain)
            }

            Button {
                selectedTab = .dinners
            } label: {
                Text("See All Dinners").frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }

    private var timeGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Plan tonight early"
        case 12..<17: return "Afternoon prep check"
        case 17..<22: return "Dinner window is open"
        default: return "Set tomorrow’s dinner"
        }
    }

    private var heroSubtitle: String {
        if let recipe = tonightRecipe {
            return "\(recipe.title) · \(recipe.cookTimeMinutes) min"
        }
        return "One clear path: pick dinner → start prep → shop what’s missing."
    }

    private var weekdayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: Date())
    }

    private var tonightRecipe: Recipe? {
        store.tonightRecipe()
    }

    private var under20Dinners: [Recipe] {
        store.recipes
            .filter { $0.cookTimeMinutes <= 20 }
            .sorted { $0.cookTimeMinutes < $1.cookTimeMinutes }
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
