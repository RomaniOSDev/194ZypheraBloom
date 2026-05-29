import Foundation

enum PortionScaler {
    static func scaledIngredients(
        _ ingredients: [String],
        basePortions: Int,
        targetPortions: Int
    ) -> [String] {
        guard basePortions > 0, targetPortions > 0, basePortions != targetPortions else {
            return ingredients
        }
        let ratio = Double(targetPortions) / Double(basePortions)
        return ingredients.map { scaleLine($0, ratio: ratio) }
    }

    private static func scaleLine(_ line: String, ratio: Double) -> String {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard let regex = try? NSRegularExpression(pattern: "^([0-9]+(?:\\.[0-9]+)?)\\s+(.*)$"),
              let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
              let numRange = Range(match.range(at: 1), in: trimmed),
              let restRange = Range(match.range(at: 2), in: trimmed),
              let value = Double(trimmed[numRange]) else {
            return line
        }
        let scaled = value * ratio
        let formatted: String
        if scaled.truncatingRemainder(dividingBy: 1) == 0 {
            formatted = String(Int(scaled.rounded()))
        } else {
            formatted = String(format: "%.1f", scaled)
        }
        return "\(formatted) \(trimmed[restRange])"
    }
}
