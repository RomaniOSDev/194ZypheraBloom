import SwiftUI

struct RecipeDetailView: View {
    let recipeID: String
    @EnvironmentObject private var store: AppStorage
    @State private var isFavorite = false
    @State private var targetPortions = 4
    @State private var showCookingMode = false
    @State private var showEditSheet = false
    @State private var showGroceryConfirm = false

    private var recipe: Recipe? {
        store.recipes.first { $0.id == recipeID }
    }

    var body: some View {
        ZStack {
            AppBackgroundView()
            Group {
                if let recipe {
                    detailContent(recipe)
                } else {
                    Text("Recipe not found")
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
        .navigationTitle(recipe?.title ?? "Recipe")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationChrome()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        FeedbackManager.lightTap()
                        showEditSheet = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button {
                        if let recipe { duplicate(recipe) }
                    } label: {
                        Label("Duplicate", systemImage: "plus.square.on.square")
                    }
                    Button {
                        FeedbackManager.lightTap()
                        showCookingMode = true
                    } label: {
                        Label("Cooking Mode", systemImage: "flame.fill")
                    }
                    Button {
                        showGroceryConfirm = true
                    } label: {
                        Label("Add to Shop", systemImage: "cart.badge.plus")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(width: 44, height: 44)
                }
            }
        }
        .fullScreenCover(isPresented: $showCookingMode) {
            if let recipe {
                CookingModeView(recipe: recipe, portions: targetPortions)
                    .environmentObject(store)
            }
        }
        .sheet(isPresented: $showEditSheet) {
            if let recipe {
                RecipeFormView(viewModel: nil, mode: .edit(recipe))
                    .environmentObject(store)
            }
        }
        .alert("Add to Shop List?", isPresented: $showGroceryConfirm) {
            Button("Add", role: .none) {
                if let recipe {
                    store.addIngredientsToGrocery(from: recipe, portions: targetPortions)
                    FeedbackManager.success()
                }
            }
            Button("Cancel", role: .cancel) {
                FeedbackManager.lightTap()
            }
        } message: {
            Text("Ingredients will be added to your shop list, skipping pantry staples.")
        }
        .onAppear {
            refreshState()
        }
        .onChange(of: store.recipes) { _ in
            refreshState()
        }
    }

    @ViewBuilder
    private func detailContent(_ recipe: Recipe) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                RecipeHeroCard(recipe: recipe)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ActionTileCell(icon: "flame.fill", title: "Cook") { showCookingMode = true }
                    ActionTileCell(icon: "cart.badge.plus", title: "Shop") { showGroceryConfirm = true }
                    ActionTileCell(icon: "pencil", title: "Edit") { showEditSheet = true }
                }

                if !recipe.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(recipe.tags) { tag in
                                Label(tag.rawValue, systemImage: tag.iconName)
                                    .font(.caption.bold())
                                    .foregroundStyle(Color("AppTextPrimary"))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color("AppPrimary").opacity(0.4))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                HStack {
                    Button {
                        isFavorite.toggle()
                        store.toggleFavorite(recipeID: recipe.id, isFavorite: isFavorite)
                        if isFavorite {
                            FeedbackManager.mediumImpact()
                            FeedbackManager.favoriteSound()
                        } else {
                            FeedbackManager.lightTap()
                        }
                    } label: {
                        Label(isFavorite ? "Favorited" : "Favorite", systemImage: isFavorite ? "heart.fill" : "heart")
                            .font(.subheadline.bold())
                            .foregroundStyle(isFavorite ? Color("AppAccent") : Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity)
                            .appCard(highlighted: isFavorite, padding: 12)
                    }
                    .buttonStyle(.plain)
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeaderBar(title: "Portions", trailing: "\(targetPortions) servings")
                    Stepper("Adjust portions", value: $targetPortions, in: 1...24)
                        .foregroundStyle(Color("AppTextPrimary"))
                }
                .appCard(padding: 14, elevation: .raised)

                let swaps = IngredientSwapAdvisor.suggestions(for: recipe)
                if !swaps.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeaderBar(title: "Ingredient Swaps")
                        ForEach(swaps) { suggestion in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(suggestion.original)
                                    .font(.caption.bold())
                                    .foregroundStyle(Color("AppTextSecondary"))
                                Text(suggestion.swap)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text(suggestion.reason)
                                    .font(.caption)
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .appCard(padding: 12)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    SectionHeaderBar(title: "Prep Window")
                    Text(WeeklyBloomScore.prepWindowLabel(for: recipe))
                        .font(.subheadline.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                }
                .appCard(padding: 14, elevation: .raised)

                if !recipe.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeaderBar(title: "Notes")
                        Text(recipe.notes)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .font(.body)
                    }
                    .appCard(padding: 14, elevation: .raised)
                }

                SectionHeaderBar(title: "Ingredients")
                let scaled = PortionScaler.scaledIngredients(
                    recipe.ingredients,
                    basePortions: recipe.defaultPortions,
                    targetPortions: targetPortions
                )
                ForEach(Array(scaled.enumerated()), id: \.offset) { index, item in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                            .frame(width: 26, height: 26)
                            .background(Color("AppPrimary"))
                            .clipShape(Circle())
                        Text(item)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .appCard(padding: 12)
                }

                SectionHeaderBar(title: "Instructions")
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                            .frame(width: 28, height: 28)
                            .background(
                                LinearGradient(
                                    colors: [Color("AppPrimary"), Color("AppAccent")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                        Text(step)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .appCard(padding: 12)
                }

                Button {
                    FeedbackManager.lightTap()
                    showCookingMode = true
                } label: {
                    Label("Start Cooking Mode", systemImage: "flame.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(20)
        }
        .appScrollScreenStyle()
    }

    private func refreshState() {
        guard let recipe else { return }
        store.markRecipeViewed(id: recipe.id)
        isFavorite = recipe.isFavorite
        targetPortions = recipe.defaultPortions
    }

    private func duplicate(_ recipe: Recipe) {
        store.duplicateRecipe(recipe)
        FeedbackManager.success()
    }
}

struct RecipeCardIllustration: View {
    let title: String
    var recipeID: String? = nil

    var body: some View {
        RecipeThumbnailView(title: title, size: 120, recipeID: recipeID)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .appCard(padding: 16, elevation: .raised)
    }
}
