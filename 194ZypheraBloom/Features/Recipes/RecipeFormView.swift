import SwiftUI

struct RecipeFormView: View {
    enum Mode {
        case add
        case edit(Recipe)
    }

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStorage
    var viewModel: RecipesViewModel?
    let mode: Mode

    @State private var title = ""
    @State private var ingredients = ""
    @State private var steps = ""
    @State private var cookTime = 30
    @State private var portions = 4
    @State private var notes = ""
    @State private var selectedTags: Set<RecipeTag> = []
    @State private var errorMessage: String?
    @State private var shakeTrigger = 0

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                Form {
                    Section {
                        TextField("Recipe title", text: $title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .shake(trigger: shakeTrigger)
                        if let errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section(header: Text("Cook Time & Portions").foregroundStyle(Color("AppTextSecondary"))) {
                        Stepper("\(cookTime) min", value: $cookTime, in: 1...480)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Stepper("\(portions) portions", value: $portions, in: 1...24)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section(header: Text("Tags").foregroundStyle(Color("AppTextSecondary"))) {
                        ForEach(RecipeTag.allCases) { tag in
                            Toggle(isOn: tagBinding(tag)) {
                                Label(tag.rawValue, systemImage: tag.iconName)
                                    .foregroundStyle(Color("AppTextPrimary"))
                            }
                            .tint(Color("AppPrimary"))
                        }
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section(header: Text("Notes").foregroundStyle(Color("AppTextSecondary"))) {
                        TextField("Personal notes", text: $notes, axis: .vertical)
                            .lineLimit(2...5)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section(header: Text("Ingredients (one per line)").foregroundStyle(Color("AppTextSecondary"))) {
                        TextField("e.g. 2 cups flour", text: $ingredients, axis: .vertical)
                            .lineLimit(4...8)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section(header: Text("Steps (one per line)").foregroundStyle(Color("AppTextSecondary"))) {
                        TextField("e.g. Preheat oven", text: $steps, axis: .vertical)
                            .lineLimit(4...10)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface"))
                }
                .appScrollScreenStyle()
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        FeedbackManager.lightTap()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
            .appNavigationChrome()
        }
        .preferredColorScheme(.dark)
        .onAppear(perform: loadExisting)
    }

    private var navigationTitle: String {
        switch mode {
        case .add: return "Add New Recipe"
        case .edit: return "Edit Recipe"
        }
    }

    private func tagBinding(_ tag: RecipeTag) -> Binding<Bool> {
        Binding(
            get: { selectedTags.contains(tag) },
            set: { isOn in
                if isOn { selectedTags.insert(tag) } else { selectedTags.remove(tag) }
            }
        )
    }

    private func loadExisting() {
        guard case .edit(let recipe) = mode else { return }
        title = recipe.title
        ingredients = recipe.ingredients.joined(separator: "\n")
        steps = recipe.steps.joined(separator: "\n")
        cookTime = recipe.cookTimeMinutes
        portions = recipe.defaultPortions
        notes = recipe.notes
        selectedTags = Set(recipe.tags)
    }

    private func save() {
        if let error = viewModel?.saveRecipe(
            existingID: existingID,
            title: title,
            ingredients: ingredients,
            steps: steps,
            cookTime: cookTime,
            tags: selectedTags,
            notes: notes,
            portions: portions
        ) ?? saveViaStore() {
            errorMessage = error
            shakeTrigger += 1
            FeedbackManager.warning()
        } else {
            dismiss()
        }
    }

    private var existingID: String? {
        if case .edit(let recipe) = mode { return recipe.id }
        return nil
    }

    private func saveViaStore() -> String? {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return "Title is required." }
        guard cookTime > 0 else { return "Cook time must be greater than zero." }

        let ingredientList = ingredients
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        let stepList = steps
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard !ingredientList.isEmpty else { return "Add at least one ingredient." }
        guard !stepList.isEmpty else { return "Add at least one step." }

        if let existingID,
           let index = store.recipes.firstIndex(where: { $0.id == existingID }) {
            var recipe = store.recipes[index]
            recipe.title = trimmedTitle
            recipe.ingredients = ingredientList
            recipe.steps = stepList
            recipe.cookTimeMinutes = cookTime
            recipe.tags = Array(selectedTags)
            recipe.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            recipe.defaultPortions = portions
            store.recipes[index] = recipe
        } else {
            let recipe = Recipe(
                title: trimmedTitle,
                ingredients: ingredientList,
                steps: stepList,
                cookTimeMinutes: cookTime,
                tags: Array(selectedTags),
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                defaultPortions: portions
            )
            store.recipes.insert(recipe, at: 0)
        }
        store.recordMeaningfulActivity()
        FeedbackManager.success()
        return nil
    }
}
