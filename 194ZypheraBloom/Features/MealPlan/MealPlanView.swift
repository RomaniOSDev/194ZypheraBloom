import SwiftUI

struct MealPlanView: View {
    @EnvironmentObject private var store: AppStorage
    @State private var showSuccessCheck = false
    @State private var pickingDay: MealPlanDay?
    @State private var showGroceryConfirm = false

    var body: some View {
        ZStack {
            AppBackgroundView()
            ScrollView {
                VStack(spacing: 16) {
                StatsSummaryCard(metrics: [
                    (value: "\(filledDaysCount)", label: "Planned", icon: "calendar"),
                    (value: "\(linkedRecipesCount)", label: "Dinners", icon: "fork.knife"),
                    (value: "\(store.mealPlansCompleted)", label: "Saved", icon: "checkmark.seal.fill")
                ])

                HStack(spacing: 10) {
                    Button {
                        FeedbackManager.lightTap()
                        store.copyMealPlanFromPreviousWeek()
                    } label: {
                        Label("Copy Last Week", systemImage: "doc.on.doc")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(store.previousMealPlanDays.isEmpty)
                    .opacity(store.previousMealPlanDays.isEmpty ? 0.5 : 1)
                }

                SectionHeaderBar(title: "This Week")

                ForEach($store.mealPlanDays) { $day in
                    MealPlanDayCell(
                        dayLabel: day.dayLabel,
                        mealTitle: displayTitle(for: day),
                        hasRecipe: day.recipeID != nil,
                        onTap: {
                            FeedbackManager.lightTap()
                            pickingDay = day
                        },
                        onClear: day.recipeID != nil ? {
                            day.recipeID = nil
                            day.mealName = ""
                            FeedbackManager.lightTap()
                        } : nil
                    )
                }

                Button { savePlan() } label: {
                    Text("Save Weekly Plan").frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!canCompletePlan)
                .opacity(canCompletePlan ? 1 : 0.5)

                Button { showGroceryConfirm = true } label: {
                    Label("Build Shop List from Week", systemImage: "cart.badge.plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(!hasLinkedRecipes)
                .opacity(hasLinkedRecipes ? 1 : 0.5)
            }
            .padding(16)
            }
        }
        .sheet(item: $pickingDay) { day in
            RecipePickerSheet(dayID: day.id).environmentObject(store)
        }
        .alert("Build Shop List?", isPresented: $showGroceryConfirm) {
            Button("Build") {
                store.generateGroceryFromMealPlan()
                showSuccessCheck = true
            }
            Button("Cancel", role: .cancel) { FeedbackManager.lightTap() }
        } message: {
            Text("Ingredients from this week’s dinners will be added, skipping pantry staples.")
        }
        .overlay { SuccessCheckmarkOverlay(isVisible: $showSuccessCheck) }
        .navigationTitle("This Week")
        .navigationBarTitleDisplayMode(.large)
        .appNavigationChrome()
        .appTabBarSafePadding()
    }

    private func displayTitle(for day: MealPlanDay) -> String {
        if let recipeID = day.recipeID,
           let recipe = store.recipes.first(where: { $0.id == recipeID }) {
            return recipe.title
        }
        return day.mealName
    }

    private var filledDaysCount: Int {
        store.mealPlanDays.filter { $0.recipeID != nil || !$0.mealName.isEmpty }.count
    }

    private var linkedRecipesCount: Int {
        store.mealPlanDays.filter { $0.recipeID != nil }.count
    }

    private var canCompletePlan: Bool { filledDaysCount >= 3 }
    private var hasLinkedRecipes: Bool { linkedRecipesCount > 0 }

    private func savePlan() {
        guard canCompletePlan else { return }
        store.completeMealPlan()
        FeedbackManager.success()
        showSuccessCheck = true
    }
}

private struct RecipePickerSheet: View {
    let dayID: String
    @EnvironmentObject private var store: AppStorage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                List {
                    if store.recipes.isEmpty {
                        Text("Add dinners first to fill the week.")
                            .foregroundStyle(Color("AppTextSecondary"))
                    } else {
                        ForEach(store.recipes) { recipe in
                            Button { select(recipe) } label: {
                                RecipeListCell(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                            .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                }
                .listStyle(.plain)
                .appScrollScreenStyle()
                .navigationTitle("Choose Dinner")
                .navigationBarTitleDisplayMode(.inline)
                .appNavigationChrome()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { FeedbackManager.lightTap(); dismiss() }
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func select(_ recipe: Recipe) {
        guard let index = store.mealPlanDays.firstIndex(where: { $0.id == dayID }) else { return }
        store.mealPlanDays[index].recipeID = recipe.id
        store.mealPlanDays[index].mealName = recipe.title
        FeedbackManager.success()
        dismiss()
    }
}
