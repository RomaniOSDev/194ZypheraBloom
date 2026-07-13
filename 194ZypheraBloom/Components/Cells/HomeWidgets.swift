import SwiftUI

struct HomeHeroBanner: View {
    let greeting: String
    let subtitle: String

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AppFeatureIllustration(style: .dashboard, cornerRadius: 22, showsIconOverlay: false)
                .frame(height: 180)

            LinearGradient(
                colors: [Color.clear, Color("AppBackground").opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(greeting)
                    .font(.title2.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(18)
        }
        .frame(height: 180)
        .appHeroFrame(cornerRadius: 22, highlighted: true)
    }
}

struct HomeWeeklyBloomWidget: View {
    let bloom: WeeklyBloomScore
    let prepWindow: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Weeknight Rhythm")
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(bloom.levelTitle)
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppAccent"))
                }
                Spacer()
                ZStack {
                    ProgressRingView(progress: Double(bloom.score) / 100.0, lineWidth: 6)
                        .frame(width: 54, height: 54)
                    Text("\(bloom.score)")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .monospacedDigit()
                }
            }

            Text(bloom.summary)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                bloomMetric(title: "Plan", value: bloom.mealPlanProgress)
                bloomMetric(title: "Shop", value: bloom.groceryProgress)
                bloomMetric(title: "Cook", value: bloom.cookingProgress)
                bloomMetric(title: "Streak", value: bloom.streakProgress)
            }

            HStack(spacing: 8) {
                Image(systemName: "clock.badge.checkmark")
                    .foregroundStyle(Color("AppAccent"))
                Text(prepWindow)
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color("AppPrimary").opacity(0.16))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .appCard(highlighted: bloom.score >= 50, padding: 16, elevation: .raised)
    }

    private func bloomMetric(title: String, value: Int) -> some View {
        VStack(spacing: 4) {
            Text("+\(value)")
                .font(.caption.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .monospacedDigit()
            Text(title)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color("AppSurface").opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct HomeQuickWidget: View {
    let style: AppIllustrationStyle
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: {
            FeedbackManager.lightTap()
            action()
        }) {
            ZStack(alignment: .bottomLeading) {
                AppFeatureIllustration(style: style, cornerRadius: 16, showsIconOverlay: false)
                    .frame(height: 120)

                LinearGradient(
                    colors: [Color.clear, Color("AppBackground").opacity(0.88)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(value)
                        .font(.caption2)
                        .foregroundStyle(Color("AppAccent"))
                }
                .padding(10)
            }
            .frame(height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppDepthStyle.borderGradient(highlighted: false), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct HomeTimerQuickWidget: View {
    let activeCount: Int
    let action: () -> Void

    var body: some View {
        Button(action: {
            FeedbackManager.lightTap()
            action()
        }) {
            ZStack {
                ZStack {
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.55), Color("AppSurface"), Color("AppBackground").opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    LinearGradient(
                        colors: [Color("AppTextPrimary").opacity(0.12), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                }
                VStack(spacing: 8) {
                    Image(systemName: "timer")
                        .font(.title2)
                        .foregroundStyle(Color("AppAccent"))
                    Text("Timers")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(activeCount == 0 ? "None active" : "\(activeCount) running")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .frame(height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppDepthStyle.borderGradient(highlighted: activeCount > 0), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct HomeTodayMealWidget: View {
    let dayLabel: String
    let mealTitle: String
    let hasPlan: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            FeedbackManager.lightTap()
            action()
        }) {
            HStack(spacing: 14) {
                AppFeatureIllustration(style: .mealPlan, cornerRadius: 14, showsIconOverlay: false)
                    .frame(width: 72, height: 72)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Today's Meal")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppAccent"))
                    Text(dayLabel)
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                    Text(hasPlan ? mealTitle : "Plan something delicious")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .appCard(highlighted: hasPlan, padding: 12)
        }
        .buttonStyle(.plain)
    }
}

struct HomeGroceryProgressWidget: View {
    let remaining: Int
    let total: Int
    let action: () -> Void

    var body: some View {
        Button(action: {
            FeedbackManager.lightTap()
            action()
        }) {
            HStack(spacing: 14) {
                ZStack(alignment: .bottomTrailing) {
                    AppFeatureIllustration(style: .grocery, cornerRadius: 14, showsIconOverlay: false)
                        .frame(width: 72, height: 72)
                    if total > 0 {
                        Text("\(remaining)")
                            .font(.caption2.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                            .padding(5)
                            .background(Color("AppPrimary"))
                            .clipShape(Circle())
                            .offset(x: 4, y: 4)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Shop List")
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    if total == 0 {
                        Text("Add items for tonight’s dinner")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    } else {
                        ProgressRingView(
                            progress: Double(total - remaining) / Double(total),
                            lineWidth: 5
                        )
                        .frame(width: 36, height: 36)
                        Text("\(remaining) items left · \(total - remaining) done")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .appCard(padding: 12, elevation: .raised)
        }
        .buttonStyle(.plain)
    }
}

struct WeeknightPicksPanel: View {
    let picks: [Recipe]
    let onImport: (Recipe) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderBar(title: "Fast Dinners", trailing: "Curated")
            Text("Plant-forward dinners designed for busy evenings. Tap Add to keep one in your list.")
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))

            ForEach(picks.prefix(4)) { recipe in
                HStack(spacing: 12) {
                    RecipeThumbnailView(title: recipe.title, size: 52, recipeID: recipe.id)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(recipe.title)
                            .font(.subheadline.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                            .lineLimit(1)
                        Text("\(recipe.cookTimeMinutes) min · \(recipe.tags.map(\.rawValue).joined(separator: ", "))")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .lineLimit(1)
                    }
                    Spacer()
                    Button("Add") {
                        onImport(recipe)
                    }
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppAccent"))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color("AppPrimary").opacity(0.22))
                    .clipShape(Capsule())
                }
                .appCard(padding: 12)
            }
        }
    }
}

struct HomeActiveTimersWidget: View {
    let timers: [DishTimerItem]
    let displayRemaining: (DishTimerItem) -> Int
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderBar(title: "Active Timers", trailing: "\(timers.count)")

            ForEach(timers.prefix(2)) { timer in
                HStack {
                    ProgressRingView(
                        progress: timer.durationSeconds == 0 ? 0 : 1 - Double(displayRemaining(timer)) / Double(timer.durationSeconds),
                        lineWidth: 4
                    )
                    .frame(width: 32, height: 32)
                    Text(timer.dishName)
                        .font(.subheadline.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                    Spacer()
                    Text(DishTimerViewModel.formatTime(displayRemaining(timer)))
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppAccent"))
                        .monospacedDigit()
                }
                .appCard(padding: 10)
            }

            Button(action: action) {
                Text("Open Timers")
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppPrimary"))
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

struct HomeRecentRecipeWidget: View {
    let recipes: [Recipe]
    let onSelect: (Recipe) -> Void
    let onSeeAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderBar(title: "Recent Recipes", trailing: "See all")
            if recipes.isEmpty {
                Text("Add your first recipe to see it here.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .appCard(padding: 14)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(recipes.prefix(6)) { recipe in
                            Button {
                                FeedbackManager.lightTap()
                                onSelect(recipe)
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Image(RecipeVisualCatalog.imageName(for: recipe.id))
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 140, height: 88)
                                        .clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        .overlay(alignment: .bottomLeading) {
                                            Text(recipe.title)
                                                .font(.caption.bold())
                                                .foregroundStyle(Color("AppTextPrimary"))
                                                .lineLimit(2)
                                                .padding(8)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .background(
                                                    LinearGradient(
                                                        colors: [Color.clear, Color("AppBackground").opacity(0.9)],
                                                        startPoint: .top,
                                                        endPoint: .bottom
                                                    )
                                                )
                                        }
                                    Label("\(recipe.cookTimeMinutes) min", systemImage: "clock")
                                        .font(.caption2)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                .frame(width: 140)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            Button(action: onSeeAll) {
                Text("Browse All Recipes")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }
}

struct HomeCookingLogWidget: View {
    let entry: CookingLogEntry?
    let action: () -> Void

    var body: some View {
        Button(action: {
            FeedbackManager.lightTap()
            action()
        }) {
            HStack(spacing: 14) {
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundStyle(Color("AppAccent"))
                    .frame(width: 44, height: 44)
                    .background(Color("AppPrimary").opacity(0.22))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text("Last Cooked")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppAccent"))
                    if let entry {
                        Text(entry.recipeTitle)
                            .font(.subheadline.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                            .lineLimit(1)
                        Text(entry.cookedAt, style: .relative)
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    } else {
                        Text("Complete Cooking Mode to log sessions")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .appCard(padding: 14)
        }
        .buttonStyle(.plain)
    }
}
