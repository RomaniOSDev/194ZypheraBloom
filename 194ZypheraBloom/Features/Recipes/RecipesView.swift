import SwiftUI

struct RecipesView: View {
    @EnvironmentObject private var store: AppStorage
    @StateObject private var viewModel = RecipesViewModel()
    @State private var navigationPath = [Recipe]()

    private var showsFloatingActionButton: Bool {
        !(store.recipes.isEmpty && viewModel.searchText.isEmpty && viewModel.activeFilter == .all)
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                AppBackgroundView()
                ZStack {
                    VStack(spacing: 0) {
                        recipesSummary
                        filterBar
                        if store.recipes.isEmpty && viewModel.searchText.isEmpty && viewModel.activeFilter == .all {
                            emptyState
                        } else if viewModel.filteredRecipes.isEmpty {
                            noResultsState
                        } else {
                            recipeList
                        }
                    }

                    if viewModel.showStarBurst {
                        StarBurstView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    }

                    if showsFloatingActionButton {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                FloatingActionButton(icon: "plus") {
                                    FeedbackManager.lightTap()
                                    viewModel.showAddSheet = true
                                }
                                .padding(.trailing, 20)
                                .padding(.bottom, 12)
                            }
                        }
                    }

                    SuccessCheckmarkOverlay(isVisible: $viewModel.showSuccessCheck)
                }
            }
            .navigationTitle("Recipes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort", selection: $viewModel.sortOption) {
                            ForEach(RecipeSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle.fill")
                            .foregroundStyle(Color("AppPrimary"))
                            .frame(width: 44, height: 44)
                    }
                }
            }
            .appNavigationChrome()
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search recipes"
            )
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipeID: recipe.id)
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                RecipeFormView(viewModel: viewModel, mode: .add)
                    .environmentObject(store)
            }
        }
        .onAppear { viewModel.bind(store: store) }
    }

    private var recipesSummary: some View {
        HStack(spacing: 12) {
            summaryPill(value: "\(store.recipes.count)", label: "Total", icon: "book.fill")
            summaryPill(value: "\(store.recipes.filter(\.isFavorite).count)", label: "Favorites", icon: "heart.fill")
            summaryPill(value: "\(store.recipesViewed)", label: "Viewed", icon: "eye.fill")
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 6)
    }

    private func summaryPill(value: String, label: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color("AppAccent"))
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 10, elevation: .raised)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RecipeFilterChip.allCases) { chip in
                    FilterChipCell(
                        title: chip.rawValue,
                        isSelected: viewModel.activeFilter == chip
                    ) {
                        FeedbackManager.lightTap()
                        viewModel.activeFilter = chip
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 20) {
                if !store.availableStarterRecipes.isEmpty {
                    WeeknightPicksPanel(picks: store.availableStarterRecipes) { recipe in
                        store.importStarterRecipe(recipe)
                    }
                    .padding(.horizontal, 16)
                }

                EmptyStatePanel(
                    icon: "fork.knife",
                    title: "Build your weeknight cookbook",
                    message: "Import curated picks or add your own recipes to start cooking.",
                    actionTitle: "Add New Recipe"
                ) {
                    viewModel.showAddSheet = true
                }
                .padding(.horizontal, 16)
            }
            .padding(.top, 16)
            .padding(.bottom, AppLayoutMetrics.tabBarClearance)
        }
        .appScrollScreenStyle()
    }

    private var noResultsState: some View {
        ScrollView {
            EmptyStatePanel(
                icon: "magnifyingglass",
                title: "No matches",
                message: "Try another filter or search term."
            )
            .padding(.top, 16)
            .padding(.bottom, AppLayoutMetrics.tabBarClearance)
        }
        .appScrollScreenStyle()
    }

    private var recipeList: some View {
        List {
            ForEach(viewModel.filteredRecipes) { recipe in
                Button {
                    FeedbackManager.lightTap()
                    viewModel.openRecipe(recipe)
                    navigationPath.append(recipe)
                } label: {
                    RecipeListCell(recipe: recipe)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .swipeActions(edge: .leading) {
                    Button { viewModel.toggleFavorite(recipe) } label: {
                        Label("Favorite", systemImage: recipe.isFavorite ? "heart.slash" : "heart.fill")
                    }
                    .tint(Color("AppPrimary"))
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button { viewModel.duplicateRecipe(recipe) } label: {
                        Label("Duplicate", systemImage: "plus.square.on.square")
                    }
                    .tint(Color("AppAccent"))
                    Button(role: .destructive) { viewModel.deleteRecipe(recipe) } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .appScrollScreenStyle()
        .appTabBarSafePadding()
    }
}
