import SwiftUI

struct GroceryOrganizerView: View {
    @EnvironmentObject private var store: AppStorage
    @StateObject private var viewModel = GroceryViewModel()
    @State private var editMode: EditMode = .inactive

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                ZStack(alignment: .bottomTrailing) {
                    if !viewModel.isEmpty {
                        groceryList
                    } else {
                        emptyState
                    }

                    if !viewModel.isEmpty {
                        FloatingActionButton(icon: "plus") {
                            FeedbackManager.lightTap()
                            viewModel.showAddSheet = true
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 12)
                    }

                    SuccessCheckmarkOverlay(isVisible: $viewModel.showSuccessCheck)
                }
            }
            .navigationTitle("Grocery Organizer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Section("Templates") {
                            ForEach(GroceryTemplate.all) { template in
                                Button(template.name) { viewModel.applyTemplate(template) }
                            }
                        }
                        Section("Sort") {
                            ForEach(GrocerySortMode.allCases) { mode in
                                Button {
                                    viewModel.setSortMode(mode)
                                    editMode = mode == .manual ? .active : .inactive
                                } label: {
                                    HStack {
                                        Text(mode.rawValue)
                                        if store.grocerySortMode == mode { Image(systemName: "checkmark") }
                                    }
                                }
                            }
                        }
                        Section("Actions") {
                            Button("Uncheck All") { viewModel.uncheckAll() }
                            Button("Clear Completed") { viewModel.clearCompleted() }
                        }
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundStyle(Color("AppPrimary"))
                            .frame(width: 44, height: 44)
                    }
                }
            }
            .environment(\.editMode, $editMode)
            .appNavigationChrome()
            .sheet(isPresented: $viewModel.showAddSheet) {
                GroceryItemFormView(viewModel: viewModel, mode: .add)
            }
            .sheet(item: $viewModel.editingItem) { item in
                GroceryItemFormView(viewModel: viewModel, mode: .edit(item))
            }
        }
        .onAppear {
            viewModel.bind(store: store)
            editMode = store.grocerySortMode == .manual ? .active : .inactive
        }
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 16) {
                EmptyStatePanel(
                    icon: "cart.fill",
                    title: "Your list is empty",
                    message: "Add groceries or apply a quick template to get started.",
                    actionTitle: "Add Item"
                ) {
                    viewModel.showAddSheet = true
                }
                templatesQuickAdd
            }
            .padding(.top, 16)
            .padding(.bottom, AppLayoutMetrics.tabBarClearance)
        }
        .appScrollScreenStyle()
    }

    private var templatesQuickAdd: some View {
        VStack(spacing: 10) {
            SectionHeaderBar(title: "Quick Templates")
            ForEach(GroceryTemplate.all) { template in
                Button {
                    viewModel.applyTemplate(template)
                } label: {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(Color("AppAccent"))
                        Text(template.name)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Spacer()
                        Text("\(template.items.count) items")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .appCard(padding: 12)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }

    private var groceryList: some View {
        List {
            Section {
                GroceryHeaderBar(remaining: viewModel.remainingCount, total: viewModel.totalCount)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            ForEach(viewModel.itemsByCategory, id: \.0) { category, items in
                Section {
                    ForEach(items) { item in
                        GroceryListCell(item: item) {
                            viewModel.toggleComplete(item)
                        }
                        .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(viewModel.pulseItemID == item.id ? Color("AppAccent").opacity(0.35) : Color.clear)
                        )
                        .animation(.easeInOut(duration: 0.4), value: viewModel.pulseItemID)
                        .onChange(of: viewModel.pulseItemID) { newID in
                            if newID == item.id {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    if viewModel.pulseItemID == item.id { viewModel.pulseItemID = nil }
                                }
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { viewModel.deleteItem(item) } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                viewModel.editingItem = item
                                FeedbackManager.lightTap()
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(Color("AppPrimary"))
                        }
                    }
                    .onMove { source, destination in
                        viewModel.moveItem(in: category, from: source, to: destination)
                    }
                } header: {
                    SectionHeaderBar(
                        title: category.rawValue,
                        trailing: "\(items.filter { !$0.isCompleted }.count)/\(items.count)"
                    )
                }
            }
        }
        .listStyle(.plain)
        .appScrollScreenStyle()
        .appTabBarSafePadding()
    }
}

private struct GroceryItemFormView: View {
    enum Mode { case add, edit(GroceryItem) }

    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: GroceryViewModel
    let mode: Mode

    @State private var name = ""
    @State private var category: GroceryCategory = .produce

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                Form {
                    Section {
                        TextField("Item name", text: $name)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .shake(trigger: viewModel.shakeTrigger)
                        if let error = viewModel.addError {
                            Text(error).font(.caption).foregroundStyle(.red)
                        }
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section {
                        Picker("Category", selection: $category) {
                            ForEach(GroceryCategory.allCases) { cat in
                                Text(cat.rawValue).tag(cat)
                            }
                        }
                        .foregroundStyle(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface"))
                }
                .appScrollScreenStyle()
                .navigationTitle(modeTitle)
                .navigationBarTitleDisplayMode(.inline)
                .appNavigationChrome()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { FeedbackManager.lightTap(); dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") { save() }.foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
        }
        .onAppear {
            if case .edit(let item) = mode {
                name = item.name
                category = item.category
            }
        }
        .preferredColorScheme(.dark)
    }

    private var modeTitle: String {
        switch mode {
        case .add: return "Add Item"
        case .edit: return "Edit Item"
        }
    }

    private func save() {
        viewModel.newItemName = name
        viewModel.newItemCategory = category
        switch mode {
        case .add: if viewModel.addItem() { dismiss() }
        case .edit(let item): if viewModel.updateItem(item, name: name, category: category) { dismiss() }
        }
    }
}
