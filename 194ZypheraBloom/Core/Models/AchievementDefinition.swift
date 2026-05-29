import Foundation

struct AchievementDefinition: Identifiable {
    let id: String
    let title: String
    let description: String
    let iconName: String

    static let all: [AchievementDefinition] = [
        AchievementDefinition(
            id: "first_discovery",
            title: "First Discovery",
            description: "Viewed your first recipe.",
            iconName: "book.fill"
        ),
        AchievementDefinition(
            id: "recipe_enthusiast",
            title: "Recipe Enthusiast",
            description: "Viewed ten different recipes.",
            iconName: "books.vertical.fill"
        ),
        AchievementDefinition(
            id: "favourites_fanatic",
            title: "Favourites Fanatic",
            description: "Added five recipes to favourites.",
            iconName: "heart.fill"
        ),
        AchievementDefinition(
            id: "meal_planner_pro",
            title: "Meal Planner Pro",
            description: "Created three complete meal plans.",
            iconName: "calendar"
        ),
        AchievementDefinition(
            id: "timer_champ",
            title: "Timer Champ",
            description: "Finished using five cooking timers.",
            iconName: "timer"
        ),
        AchievementDefinition(
            id: "culinary_explorer",
            title: "Culinary Explorer",
            description: "Explored twenty unique recipes.",
            iconName: "globe"
        ),
        AchievementDefinition(
            id: "shopping_list_master",
            title: "Shopping List Master",
            description: "Completed ten grocery lists.",
            iconName: "cart.fill"
        ),
        AchievementDefinition(
            id: "top_chef",
            title: "Top Chef",
            description: "Marked fifty favourite recipes.",
            iconName: "star.fill"
        )
    ]
}
