import Combine
import Foundation
import SwiftUI

final class GroceryViewModel: ObservableObject {
    @Published var showAddSheet = false
    @Published var showSuccessCheck = false
    @Published var pulseItemID: String?
    @Published var editingItem: GroceryItem?
    @Published var showTemplatesSheet = false

    @Published var newItemName = ""
    @Published var newItemCategory: GroceryCategory = .produce
    @Published var addError: String?
    @Published var shakeTrigger = 0

    private var store: AppStorage?

    func bind(store: AppStorage) {
        self.store = store
    }

    var itemsByCategory: [(GroceryCategory, [GroceryItem])] {
        guard let store else { return [] }
        return GroceryCategory.allCases.compactMap { category in
            let items = store.sortedGroceryItems(for: category)
            return items.isEmpty ? nil : (category, items)
        }
    }

    var isEmpty: Bool {
        store?.groceryItems.isEmpty ?? true
    }

    var remainingCount: Int {
        store?.remainingGroceryCount ?? 0
    }

    var totalCount: Int {
        store?.groceryItems.count ?? 0
    }

    func addItem() -> Bool {
        let name = newItemName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            addError = "Item name is required."
            shakeTrigger += 1
            FeedbackManager.warning()
            return false
        }
        guard let store else { return false }
        let nextSort = (store.groceryItems.map(\.sortOrder).max() ?? -1) + 1
        let item = GroceryItem(name: name, category: newItemCategory, sortOrder: nextSort)
        store.groceryItems.append(item)
        store.recordMeaningfulActivity()
        FeedbackManager.success()
        showSuccessCheck = true
        newItemName = ""
        addError = nil
        return true
    }

    func toggleComplete(_ item: GroceryItem) {
        guard let store,
              let index = store.groceryItems.firstIndex(where: { $0.id == item.id }) else { return }
        let newValue = !store.groceryItems[index].isCompleted
        store.groceryItems[index].isCompleted = newValue
        if newValue {
            FeedbackManager.mediumImpact()
            FeedbackManager.groceryCompleteSound()
            pulseItemID = item.id
            checkListCompletion(store: store)
        } else {
            FeedbackManager.lightTap()
        }
    }

    private func checkListCompletion(store: AppStorage) {
        let all = store.groceryItems
        guard !all.isEmpty, all.allSatisfy(\.isCompleted) else { return }
        store.completeGroceryList()
        FeedbackManager.success()
    }

    func deleteItem(_ item: GroceryItem) {
        store?.groceryItems.removeAll { $0.id == item.id }
        FeedbackManager.lightTap()
    }

    func updateItem(_ item: GroceryItem, name: String, category: GroceryCategory) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            addError = "Item name is required."
            shakeTrigger += 1
            FeedbackManager.warning()
            return false
        }
        guard let store,
              let index = store.groceryItems.firstIndex(where: { $0.id == item.id }) else { return false }
        store.groceryItems[index].name = trimmed
        store.groceryItems[index].category = category
        FeedbackManager.success()
        return true
    }

    func clearCompleted() {
        store?.clearCompletedGroceries()
        FeedbackManager.mediumImpact()
    }

    func uncheckAll() {
        store?.uncheckAllGroceries()
        FeedbackManager.mediumImpact()
    }

    func applyTemplate(_ template: GroceryTemplate) {
        store?.applyGroceryTemplate(template)
        FeedbackManager.success()
        showSuccessCheck = true
    }

    func setSortMode(_ mode: GrocerySortMode) {
        store?.grocerySortMode = mode
        FeedbackManager.lightTap()
    }

    func moveItem(in category: GroceryCategory, from source: IndexSet, to destination: Int) {
        guard let store, store.grocerySortMode == .manual else { return }
        var items = store.sortedGroceryItems(for: category)
        items.move(fromOffsets: source, toOffset: destination)
        for (index, item) in items.enumerated() {
            if let globalIndex = store.groceryItems.firstIndex(where: { $0.id == item.id }) {
                store.groceryItems[globalIndex].sortOrder = index
            }
        }
    }
}
