import Foundation

enum GroceryGenerator {
    static func ingredientName(from line: String) -> String {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if let regex = try? NSRegularExpression(pattern: "^[0-9]+(?:\\.[0-9]+)?\\s+(.*)$"),
           let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
           let restRange = Range(match.range(at: 1), in: trimmed) {
            return String(trimmed[restRange]).lowercased()
        }
        return trimmed.lowercased()
    }

    static func isInPantry(_ ingredientLine: String, pantry: [PantryItem]) -> Bool {
        let name = ingredientName(from: ingredientLine)
        return pantry.contains { item in
            item.inStock && (
                name.contains(item.name.lowercased()) ||
                item.name.lowercased().contains(name)
            )
        }
    }

    static func categoryForIngredient(_ line: String) -> GroceryCategory {
        let lower = line.lowercased()
        if lower.contains("milk") || lower.contains("cheese") || lower.contains("egg") || lower.contains("yogurt") || lower.contains("butter") {
            return .dairy
        }
        if lower.contains("bread") || lower.contains("bun") || lower.contains("roll") {
            return .bakery
        }
        if lower.contains("chicken") || lower.contains("beef") || lower.contains("pork") || lower.contains("fish") || lower.contains("meat") {
            return .meat
        }
        if lower.contains("frozen") || lower.contains("ice cream") {
            return .frozen
        }
        if lower.contains("rice") || lower.contains("pasta") || lower.contains("oil") || lower.contains("sauce") || lower.contains("flour") || lower.contains("spice") {
            return .pantry
        }
        if lower.contains("lettuce") || lower.contains("tomato") || lower.contains("onion") || lower.contains("garlic") || lower.contains("fruit") || lower.contains("banana") || lower.contains("apple") || lower.contains("vegetable") || lower.contains("carrot") || lower.contains("corn") {
            return .produce
        }
        return .other
    }

    static func makeGroceryItems(
        from ingredientLines: [String],
        pantry: [PantryItem],
        existing: [GroceryItem]
    ) -> [GroceryItem] {
        var result = existing
        var nextSort = (existing.map(\.sortOrder).max() ?? -1) + 1
        let existingNames = Set(existing.map { $0.name.lowercased() })

        for line in ingredientLines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { continue }
            guard !isInPantry(trimmed, pantry: pantry) else { continue }
            guard !existingNames.contains(trimmed.lowercased()) else { continue }

            let item = GroceryItem(
                name: trimmed,
                category: categoryForIngredient(trimmed),
                sortOrder: nextSort
            )
            result.append(item)
            nextSort += 1
        }
        return result
    }
}
