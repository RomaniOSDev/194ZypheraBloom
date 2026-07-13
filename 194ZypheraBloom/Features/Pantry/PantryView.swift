import SwiftUI

struct PantryView: View {
    @EnvironmentObject private var store: AppStorage
    @State private var newItemName = ""
    @State private var showSuccessCheck = false

    var body: some View {
        ZStack {
            AppBackgroundView()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                Text("Items marked as in stock are skipped when generating grocery lists.")
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))

                HStack(spacing: 12) {
                    TextField("Add pantry item", text: $newItemName)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .padding(14)
                        .appCard(padding: 0)
                    FloatingActionButton(icon: "plus") { addItem() }
                }

                if store.pantryItems.isEmpty {
                    EmptyStatePanel(
                        icon: "cabinet.fill",
                        title: "Pantry is empty",
                        message: "Add staples you usually keep at home."
                    )
                    .padding(.top, 20)
                } else {
                    SectionHeaderBar(title: "At Home", trailing: "\(store.pantryItems.filter(\.inStock).count) in stock")
                    ForEach(store.pantryItems) { item in
                        PantryListCell(
                            name: item.name,
                            inStock: item.inStock,
                            onToggle: {
                                if let index = store.pantryItems.firstIndex(where: { $0.id == item.id }) {
                                    store.pantryItems[index].inStock.toggle()
                                    FeedbackManager.lightTap()
                                }
                            },
                            onDelete: { deleteItem(item) }
                        )
                    }
                }
            }
            .padding(16)
            }
        }
        .overlay { SuccessCheckmarkOverlay(isVisible: $showSuccessCheck) }
        .navigationTitle("Pantry Staples")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationChrome()
    }

    private func addItem() {
        let name = newItemName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { FeedbackManager.warning(); return }
        store.pantryItems.append(PantryItem(name: name))
        newItemName = ""
        store.recordMeaningfulActivity()
        FeedbackManager.success()
        showSuccessCheck = true
    }

    private func deleteItem(_ item: PantryItem) {
        store.pantryItems.removeAll { $0.id == item.id }
        FeedbackManager.lightTap()
    }
}
