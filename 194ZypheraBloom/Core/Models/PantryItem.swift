import Foundation

struct PantryItem: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var inStock: Bool

    init(id: String = UUID().uuidString, name: String, inStock: Bool = true) {
        self.id = id
        self.name = name
        self.inStock = inStock
    }
}
