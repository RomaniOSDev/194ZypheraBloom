import Combine
import Foundation

final class AppStorage: ObservableObject {
    static let shared = AppStorage()

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let totalSessionsCompleted = "totalSessionsCompleted"
        static let totalMinutesUsed = "totalMinutesUsed"
        static let streakDays = "streakDays"
        static let lastActivityDate = "lastActivityDate"
        static let achievementsUnlocked = "achievementsUnlocked"
        static let recipes = "recipes"
        static let favoriteRecipeIDs = "favoriteRecipes"
        static let recipesViewed = "recipesViewed"
        static let viewedRecipeIDs = "viewedRecipeIDs"
        static let favouritesAdded = "favouritesAdded"
        static let listsCompleted = "listsCompleted"
        static let timersFinished = "timersFinished"
        static let groceryItems = "groceryItems"
        static let lastGroceryUpdated = "lastUpdated"
        static let activeTimers = "activeTimers"
        static let isSoundEnabled = "isSoundEnabled"
        static let vibrationSetting = "vibrationSetting"
        static let mealPlansCompleted = "mealPlansCompleted"
        static let mealPlanDays = "mealPlanDays"
        static let previousMealPlanDays = "previousMealPlanDays"
        static let pantryItems = "pantryItems"
        static let cookingLog = "cookingLog"
        static let grocerySortMode = "grocerySortMode"
    }

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding); objectWillChange.send() }
    }

    @Published var totalSessionsCompleted: Int {
        didSet { defaults.set(totalSessionsCompleted, forKey: Keys.totalSessionsCompleted) }
    }

    @Published var totalMinutesUsed: Int {
        didSet { defaults.set(totalMinutesUsed, forKey: Keys.totalMinutesUsed) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var lastActivityDate: Date? {
        didSet {
            if let lastActivityDate {
                defaults.set(lastActivityDate, forKey: Keys.lastActivityDate)
            } else {
                defaults.removeObject(forKey: Keys.lastActivityDate)
            }
        }
    }

    @Published var achievementsUnlocked: [String: Date] {
        didSet { saveDictionary(achievementsUnlocked, key: Keys.achievementsUnlocked) }
    }

    @Published var recipes: [Recipe] {
        didSet { save(recipes, key: Keys.recipes) }
    }

    @Published var favoriteRecipeIDs: [String] {
        didSet { save(favoriteRecipeIDs, key: Keys.favoriteRecipeIDs) }
    }

    @Published var recipesViewed: Int {
        didSet { defaults.set(recipesViewed, forKey: Keys.recipesViewed) }
    }

    @Published var viewedRecipeIDs: Set<String> {
        didSet { save(Array(viewedRecipeIDs), key: Keys.viewedRecipeIDs) }
    }

    @Published var favouritesAdded: Int {
        didSet { defaults.set(favouritesAdded, forKey: Keys.favouritesAdded) }
    }

    @Published var listsCompleted: Int {
        didSet { defaults.set(listsCompleted, forKey: Keys.listsCompleted) }
    }

    @Published var timersFinished: Int {
        didSet { defaults.set(timersFinished, forKey: Keys.timersFinished) }
    }

    @Published var groceryItems: [GroceryItem] {
        didSet {
            save(groceryItems, key: Keys.groceryItems)
            lastGroceryUpdated = Date()
        }
    }

    @Published var lastGroceryUpdated: Date? {
        didSet {
            if let lastGroceryUpdated {
                defaults.set(lastGroceryUpdated, forKey: Keys.lastGroceryUpdated)
            }
        }
    }

    @Published var activeTimers: [DishTimerItem] {
        didSet { save(activeTimers, key: Keys.activeTimers) }
    }

    @Published var isSoundEnabled: Bool {
        didSet { defaults.set(isSoundEnabled, forKey: Keys.isSoundEnabled) }
    }

    @Published var vibrationSetting: String {
        didSet { defaults.set(vibrationSetting, forKey: Keys.vibrationSetting) }
    }

    @Published var mealPlansCompleted: Int {
        didSet { defaults.set(mealPlansCompleted, forKey: Keys.mealPlansCompleted) }
    }

    @Published var mealPlanDays: [MealPlanDay] {
        didSet { save(mealPlanDays, key: Keys.mealPlanDays) }
    }

    @Published var previousMealPlanDays: [MealPlanDay] {
        didSet { save(previousMealPlanDays, key: Keys.previousMealPlanDays) }
    }

    @Published var pantryItems: [PantryItem] {
        didSet { save(pantryItems, key: Keys.pantryItems) }
    }

    @Published var cookingLog: [CookingLogEntry] {
        didSet { save(cookingLog, key: Keys.cookingLog) }
    }

    @Published var grocerySortMode: GrocerySortMode {
        didSet { defaults.set(grocerySortMode.rawValue, forKey: Keys.grocerySortMode) }
    }

    @Published var pendingAchievementBanner: AchievementDefinition?
    private var achievementBannerQueue: [AchievementDefinition] = []

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        lastActivityDate = defaults.object(forKey: Keys.lastActivityDate) as? Date
        achievementsUnlocked = Self.loadDictionary(key: Keys.achievementsUnlocked, defaults: defaults)
        let loadedRecipes = Self.load([Recipe].self, key: Keys.recipes, defaults: defaults) ?? []
        recipes = loadedRecipes.isEmpty ? StarterRecipeCatalog.weeknightPicks : loadedRecipes
        favoriteRecipeIDs = Self.load([String].self, key: Keys.favoriteRecipeIDs, defaults: defaults) ?? []
        recipesViewed = defaults.integer(forKey: Keys.recipesViewed)
        let viewed: [String] = Self.load([String].self, key: Keys.viewedRecipeIDs, defaults: defaults) ?? []
        viewedRecipeIDs = Set(viewed)
        favouritesAdded = defaults.integer(forKey: Keys.favouritesAdded)
        listsCompleted = defaults.integer(forKey: Keys.listsCompleted)
        timersFinished = defaults.integer(forKey: Keys.timersFinished)
        groceryItems = Self.load([GroceryItem].self, key: Keys.groceryItems, defaults: defaults) ?? []
        lastGroceryUpdated = defaults.object(forKey: Keys.lastGroceryUpdated) as? Date
        activeTimers = Self.load([DishTimerItem].self, key: Keys.activeTimers, defaults: defaults) ?? []
        isSoundEnabled = defaults.object(forKey: Keys.isSoundEnabled) as? Bool ?? true
        vibrationSetting = defaults.string(forKey: Keys.vibrationSetting) ?? "medium"
        mealPlansCompleted = defaults.integer(forKey: Keys.mealPlansCompleted)
        mealPlanDays = Self.load([MealPlanDay].self, key: Keys.mealPlanDays, defaults: defaults)
            ?? Self.defaultMealPlanDays()
        previousMealPlanDays = Self.load([MealPlanDay].self, key: Keys.previousMealPlanDays, defaults: defaults) ?? []
        pantryItems = Self.load([PantryItem].self, key: Keys.pantryItems, defaults: defaults) ?? []
        cookingLog = Self.load([CookingLogEntry].self, key: Keys.cookingLog, defaults: defaults) ?? []
        if let sortRaw = defaults.string(forKey: Keys.grocerySortMode),
           let mode = GrocerySortMode(rawValue: sortRaw) {
            grocerySortMode = mode
        } else {
            grocerySortMode = .manual
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDataReset),
            name: .dataReset,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func recordMeaningfulActivity(minutesAdded: Int = 0) {
        updateStreak()
        totalSessionsCompleted += 1
        if minutesAdded > 0 {
            totalMinutesUsed += minutesAdded
        }
        lastActivityDate = Date()
    }

    private func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        if let last = lastActivityDate {
            let lastDay = calendar.startOfDay(for: last)
            let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if diff == 0 {
                return
            } else if diff == 1 {
                streakDays += 1
            } else {
                streakDays = 1
            }
        } else {
            streakDays = 1
        }
    }

    func unlockAchievement(id: String) {
        guard achievementsUnlocked[id] == nil else { return }
        var updated = achievementsUnlocked
        updated[id] = Date()
        achievementsUnlocked = updated
        FeedbackManager.success()
        if let definition = AchievementDefinition.all.first(where: { $0.id == id }) {
            enqueueAchievementBanner(definition)
        }
    }

    func enqueueAchievementBanner(_ achievement: AchievementDefinition) {
        if pendingAchievementBanner == nil {
            pendingAchievementBanner = achievement
        } else {
            achievementBannerQueue.append(achievement)
        }
    }

    func dismissAchievementBanner() {
        if achievementBannerQueue.isEmpty {
            pendingAchievementBanner = nil
        } else {
            pendingAchievementBanner = achievementBannerQueue.removeFirst()
        }
    }

    func checkAchievements() {
        AchievementEvaluator.evaluateAll(store: self)
    }

    func markRecipeViewed(id: String) {
        guard !viewedRecipeIDs.contains(id) else { return }
        viewedRecipeIDs.insert(id)
        recipesViewed = viewedRecipeIDs.count
        recordMeaningfulActivity()
        checkAchievements()
    }

    func toggleFavorite(recipeID: String, isFavorite: Bool) {
        if isFavorite {
            favouritesAdded += 1
            if !favoriteRecipeIDs.contains(recipeID) {
                favoriteRecipeIDs.append(recipeID)
            }
        } else {
            favoriteRecipeIDs.removeAll { $0 == recipeID }
        }
        if let index = recipes.firstIndex(where: { $0.id == recipeID }) {
            recipes[index].isFavorite = isFavorite
        }
        checkAchievements()
    }

    func completeGroceryList() {
        listsCompleted += 1
        recordMeaningfulActivity()
        checkAchievements()
    }

    func finishTimer() {
        timersFinished += 1
        recordMeaningfulActivity(minutesAdded: 1)
        checkAchievements()
    }

    func completeMealPlan() {
        previousMealPlanDays = mealPlanDays
        mealPlansCompleted += 1
        listsCompleted += 1
        recordMeaningfulActivity()
        checkAchievements()
    }

    func logCooking(recipe: Recipe) {
        let entry = CookingLogEntry(recipeID: recipe.id, recipeTitle: recipe.title)
        cookingLog.insert(entry, at: 0)
        recordMeaningfulActivity(minutesAdded: recipe.cookTimeMinutes)
        checkAchievements()
    }

    func addIngredientsToGrocery(from recipe: Recipe, portions: Int) {
        let scaled = PortionScaler.scaledIngredients(
            recipe.ingredients,
            basePortions: recipe.defaultPortions,
            targetPortions: portions
        )
        groceryItems = GroceryGenerator.makeGroceryItems(
            from: scaled,
            pantry: pantryItems,
            existing: groceryItems
        )
        recordMeaningfulActivity()
    }

    func generateGroceryFromMealPlan() {
        var lines: [String] = []
        for day in mealPlanDays {
            if let recipeID = day.recipeID,
               let recipe = recipes.first(where: { $0.id == recipeID }) {
                lines.append(contentsOf: recipe.ingredients)
            }
        }
        groceryItems = GroceryGenerator.makeGroceryItems(
            from: lines,
            pantry: pantryItems,
            existing: groceryItems
        )
        recordMeaningfulActivity()
        FeedbackManager.success()
    }

    func applyGroceryTemplate(_ template: GroceryTemplate) {
        var nextSort = (groceryItems.map(\.sortOrder).max() ?? -1) + 1
        var updated = groceryItems
        let existing = Set(updated.map { $0.name.lowercased() })
        for entry in template.items where !existing.contains(entry.name.lowercased()) {
            updated.append(GroceryItem(name: entry.name, category: entry.category, sortOrder: nextSort))
            nextSort += 1
        }
        groceryItems = updated
        recordMeaningfulActivity()
    }

    func uncheckAllGroceries() {
        groceryItems = groceryItems.map { item in
            var copy = item
            copy.isCompleted = false
            return copy
        }
    }

    func clearCompletedGroceries() {
        groceryItems.removeAll { $0.isCompleted }
    }

    func sortedGroceryItems(for category: GroceryCategory) -> [GroceryItem] {
        let items = groceryItems.filter { $0.category == category }
        switch grocerySortMode {
        case .manual:
            return items.sorted { $0.sortOrder < $1.sortOrder }
        case .alphabetical:
            return items.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    var remainingGroceryCount: Int {
        groceryItems.filter { !$0.isCompleted }.count
    }

    func updateRecipe(_ recipe: Recipe) {
        guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        recipes[index] = recipe
    }

    func tonightRecipe() -> Recipe? {
        todayPlannedRecipe()
    }

    func setTonightDinner(_ recipe: Recipe) {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        let today = formatter.string(from: Date())
        guard let index = mealPlanDays.firstIndex(where: { $0.dayLabel == today }) else { return }
        mealPlanDays[index].recipeID = recipe.id
        mealPlanDays[index].mealName = recipe.title
        if !recipes.contains(where: { $0.id == recipe.id }) {
            recipes.insert(recipe, at: 0)
        }
        recordMeaningfulActivity()
        FeedbackManager.success()
    }

    func startPrepTimer(for recipe: Recipe) {
        let seconds = max(5, recipe.cookTimeMinutes) * 60
        var timer = DishTimerItem(dishName: "Prep · \(recipe.title)", durationSeconds: seconds)
        timer.isRunning = true
        timer.isPaused = false
        timer.startedAt = Date()
        activeTimers.insert(timer, at: 0)
        recordMeaningfulActivity(minutesAdded: 0)
        FeedbackManager.success()
    }

    var weeklyBloomScore: WeeklyBloomScore {
        WeeklyBloomScore.calculate(from: self)
    }

    func todayPlannedRecipe() -> Recipe? {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        let today = formatter.string(from: Date())
        guard let day = mealPlanDays.first(where: { $0.dayLabel == today }),
              let recipeID = day.recipeID else { return nil }
        return recipes.first { $0.id == recipeID }
            ?? StarterRecipeCatalog.recipe(withID: recipeID)
    }

    func importStarterRecipe(_ starter: Recipe) {
        guard !recipes.contains(where: { $0.id == starter.id }) else { return }
        recipes.insert(starter, at: 0)
        recordMeaningfulActivity()
        FeedbackManager.success()
    }

    var availableStarterRecipes: [Recipe] {
        StarterRecipeCatalog.weeknightPicks.filter { starter in
            !recipes.contains(where: { $0.id == starter.id })
        }
    }

    func duplicateRecipe(_ recipe: Recipe) {
        let copy = Recipe(
            title: "Copy of \(recipe.title)",
            ingredients: recipe.ingredients,
            steps: recipe.steps,
            cookTimeMinutes: recipe.cookTimeMinutes,
            isFavorite: false,
            tags: recipe.tags,
            notes: recipe.notes,
            defaultPortions: recipe.defaultPortions
        )
        recipes.insert(copy, at: 0)
        recordMeaningfulActivity()
    }

    func copyMealPlanFromPreviousWeek() {
        guard !previousMealPlanDays.isEmpty else { return }
        mealPlanDays = previousMealPlanDays
    }

    static func defaultMealPlanDays() -> [MealPlanDay] {
        ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
            .map { MealPlanDay(dayLabel: $0) }
    }

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
        reloadFromDefaults()
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    @objc private func handleDataReset() {
        reloadFromDefaults()
    }

    func reloadFromDefaults() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        lastActivityDate = defaults.object(forKey: Keys.lastActivityDate) as? Date
        achievementsUnlocked = Self.loadDictionary(key: Keys.achievementsUnlocked, defaults: defaults)
        let loadedRecipes = Self.load([Recipe].self, key: Keys.recipes, defaults: defaults) ?? []
        recipes = loadedRecipes.isEmpty ? StarterRecipeCatalog.weeknightPicks : loadedRecipes
        favoriteRecipeIDs = Self.load([String].self, key: Keys.favoriteRecipeIDs, defaults: defaults) ?? []
        recipesViewed = defaults.integer(forKey: Keys.recipesViewed)
        let viewed: [String] = Self.load([String].self, key: Keys.viewedRecipeIDs, defaults: defaults) ?? []
        viewedRecipeIDs = Set(viewed)
        favouritesAdded = defaults.integer(forKey: Keys.favouritesAdded)
        listsCompleted = defaults.integer(forKey: Keys.listsCompleted)
        timersFinished = defaults.integer(forKey: Keys.timersFinished)
        groceryItems = Self.load([GroceryItem].self, key: Keys.groceryItems, defaults: defaults) ?? []
        lastGroceryUpdated = defaults.object(forKey: Keys.lastGroceryUpdated) as? Date
        activeTimers = Self.load([DishTimerItem].self, key: Keys.activeTimers, defaults: defaults) ?? []
        isSoundEnabled = defaults.object(forKey: Keys.isSoundEnabled) as? Bool ?? true
        vibrationSetting = defaults.string(forKey: Keys.vibrationSetting) ?? "medium"
        mealPlansCompleted = defaults.integer(forKey: Keys.mealPlansCompleted)
        mealPlanDays = Self.load([MealPlanDay].self, key: Keys.mealPlanDays, defaults: defaults)
            ?? Self.defaultMealPlanDays()
        previousMealPlanDays = Self.load([MealPlanDay].self, key: Keys.previousMealPlanDays, defaults: defaults) ?? []
        pantryItems = Self.load([PantryItem].self, key: Keys.pantryItems, defaults: defaults) ?? []
        cookingLog = Self.load([CookingLogEntry].self, key: Keys.cookingLog, defaults: defaults) ?? []
        if let sortRaw = defaults.string(forKey: Keys.grocerySortMode),
           let mode = GrocerySortMode(rawValue: sortRaw) {
            grocerySortMode = mode
        } else {
            grocerySortMode = .manual
        }
        pendingAchievementBanner = nil
        achievementBannerQueue.removeAll()
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private func save(_ value: String, key: String) {
        defaults.set(value, forKey: key)
    }

    private func saveDictionary(_ dict: [String: Date], key: String) {
        let stringKeyed = dict.mapValues { $0.timeIntervalSince1970 }
        guard let data = try? encoder.encode(stringKeyed) else { return }
        defaults.set(data, forKey: key)
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String, defaults: UserDefaults) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func loadDictionary(key: String, defaults: UserDefaults) -> [String: Date] {
        guard let data = defaults.data(forKey: key),
              let raw = try? JSONDecoder().decode([String: Double].self, from: data) else {
            return [:]
        }
        return raw.mapValues { Date(timeIntervalSince1970: $0) }
    }
}
