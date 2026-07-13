import Foundation

struct WeeklyBloomScore {
    let score: Int
    let mealPlanProgress: Int
    let groceryProgress: Int
    let cookingProgress: Int
    let streakProgress: Int

    var levelTitle: String {
        switch score {
        case 0..<25: return "Getting Started"
        case 25..<50: return "Finding Rhythm"
        case 50..<75: return "Weeknight Ready"
        default: return "On Autopilot"
        }
    }

    var summary: String {
        switch score {
        case 0..<25:
            return "Pick tonight’s dinner, start a prep timer, or fill a few weekdays to build momentum."
        case 25..<50:
            return "Good progress. Keep assigning dinners and checking off shop items."
        case 50..<75:
            return "Your weeknight rhythm is forming. One more cook session pushes you higher."
        default:
            return "Strong week. Planning, shopping, and cooking are working together."
        }
    }

    static func calculate(from store: AppStorage) -> WeeklyBloomScore {
        let plannedDays = store.mealPlanDays.filter {
            $0.recipeID != nil || !$0.mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }.count
        let mealPlanProgress = min(35, plannedDays * 5)

        let totalGroceries = store.groceryItems.count
        let completedGroceries = store.groceryItems.filter(\.isCompleted).count
        let groceryProgress: Int
        if totalGroceries == 0 {
            groceryProgress = 0
        } else {
            groceryProgress = min(30, Int((Double(completedGroceries) / Double(totalGroceries)) * 30.0))
        }

        let cookingThisWeek = store.cookingLog.filter { isInCurrentWeek($0.cookedAt) }.count
        let cookingProgress = min(25, cookingThisWeek * 8)

        let streakProgress = min(10, store.streakDays * 2)

        let score = min(100, mealPlanProgress + groceryProgress + cookingProgress + streakProgress)
        return WeeklyBloomScore(
            score: score,
            mealPlanProgress: mealPlanProgress,
            groceryProgress: groceryProgress,
            cookingProgress: cookingProgress,
            streakProgress: streakProgress
        )
    }

    static func prepWindowLabel(for recipe: Recipe?) -> String {
        guard let recipe else { return "Choose tonight’s dinner to see your prep window" }
        let minutes = max(12, recipe.cookTimeMinutes)
        return "Prep window: about \(minutes) minutes end to end"
    }

    private static func isInCurrentWeek(_ date: Date) -> Bool {
        Calendar.current.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
    }
}
