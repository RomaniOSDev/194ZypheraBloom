import Foundation

struct WeeklyBloomScore {
    let score: Int
    let mealPlanProgress: Int
    let groceryProgress: Int
    let cookingProgress: Int
    let streakProgress: Int

    var levelTitle: String {
        switch score {
        case 0..<25: return "Just Planted"
        case 25..<50: return "Sprouting"
        case 50..<75: return "In Bloom"
        default: return "Full Bloom"
        }
    }

    var summary: String {
        switch score {
        case 0..<25:
            return "Plan one meal or add a weeknight pick to start growing your score."
        case 25..<50:
            return "Nice momentum. Keep filling your meal plan and checking off groceries."
        case 50..<75:
            return "Your weekly rhythm is taking shape. One more cook session pushes you higher."
        default:
            return "Strong week. You are balancing planning, shopping, and cooking beautifully."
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
        guard let recipe else { return "No meal planned yet" }
        let prepLead = max(10, recipe.cookTimeMinutes + 12)
        if prepLead <= 30 {
            return "Start prep in about \(prepLead) minutes"
        }
        return "Allow \(prepLead) minutes including prep and cook time"
    }

    private static func isInCurrentWeek(_ date: Date) -> Bool {
        Calendar.current.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
    }
}
