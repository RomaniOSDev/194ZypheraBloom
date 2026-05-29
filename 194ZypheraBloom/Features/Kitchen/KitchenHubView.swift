import SwiftUI

enum KitchenSection: String, CaseIterable {
    case grocery = "Grocery"
    case timer = "Timer"
    case plan = "Meals"
    case pantry = "Pantry"
}

struct KitchenHubView: View {
    @State private var section: KitchenSection = .grocery

    var body: some View {
        VStack(spacing: 0) {
            KitchenSegmentBar(selection: $section)

            switch section {
            case .grocery:
                GroceryOrganizerView()
            case .timer:
                DishTimerView()
            case .plan:
                MealPlanView()
            case .pantry:
                PantryView()
            }
        }
    }
}
