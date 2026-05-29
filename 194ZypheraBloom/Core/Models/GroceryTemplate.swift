import Foundation

struct GroceryTemplate: Identifiable {
    let id: String
    let name: String
    let items: [(name: String, category: GroceryCategory)]

    static let all: [GroceryTemplate] = [
        GroceryTemplate(
            id: "weekly_basics",
            name: "Weekly Basics",
            items: [
                ("Milk", .dairy),
                ("Eggs", .dairy),
                ("Bread", .bakery),
                ("Bananas", .produce),
                ("Chicken breast", .meat),
                ("Rice", .pantry),
                ("Olive oil", .pantry)
            ]
        ),
        GroceryTemplate(
            id: "bbq_night",
            name: "BBQ Night",
            items: [
                ("Beef burgers", .meat),
                ("Hot dog buns", .bakery),
                ("Lettuce", .produce),
                ("Tomatoes", .produce),
                ("BBQ sauce", .pantry),
                ("Corn", .produce),
                ("Ice cream", .frozen)
            ]
        )
    ]
}

enum GrocerySortMode: String, Codable, CaseIterable, Identifiable {
    case manual = "Manual"
    case alphabetical = "A–Z"

    var id: String { rawValue }
}
