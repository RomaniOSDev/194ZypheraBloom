import SwiftUI

struct DishTimerView: View {
    @EnvironmentObject private var store: AppStorage
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = DishTimerViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                ZStack(alignment: .bottomTrailing) {
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        Group {
                            if viewModel.isEmpty {
                                emptyState
                            } else {
                                timerList
                            }
                        }
                        .onChange(of: scenePhase) { phase in
                            viewModel.tickTimers(isActive: phase == .active)
                        }
                        .onAppear {
                            viewModel.tickTimers(isActive: scenePhase == .active)
                        }
                    }

                    if !viewModel.isEmpty {
                        FloatingActionButton(icon: "plus") {
                            FeedbackManager.lightTap()
                            viewModel.showAddSheet = true
                        }
                        .padding(.trailing, 16)
                        .padding(.bottom, 12)
                    }

                    if viewModel.showConfetti {
                        ConfettiView().frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .navigationTitle("Dish Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Toggle("Sound", isOn: $store.isSoundEnabled)
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .foregroundStyle(Color("AppPrimary"))
                            .frame(width: 44, height: 44)
                    }
                }
            }
            .appNavigationChrome()
            .sheet(isPresented: $viewModel.showAddSheet) { AddTimerSheet(viewModel: viewModel) }
            .sheet(item: $viewModel.renamingTimer) { timer in
                RenameTimerSheet(viewModel: viewModel, timer: timer)
            }
        }
        .onAppear { viewModel.bind(store: store) }
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 20) {
                EmptyStatePanel(
                    icon: "clock.fill",
                    title: "No timers yet",
                    message: "Add Your First Dish Timer or pick a quick preset.",
                    actionTitle: "Add Timer"
                ) {
                    viewModel.showAddSheet = true
                }
                presetsGrid
            }
            .padding(.top, 12)
            .padding(.bottom, AppLayoutMetrics.tabBarClearance)
        }
        .appScrollScreenStyle()
    }

    private var presetsGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderBar(title: "Quick Presets")
                .padding(.horizontal, 20)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(TimerPreset.all) { preset in
                    TimerPresetCell(preset: preset) {
                        viewModel.addFromPreset(preset)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var timerList: some View {
        List {
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(TimerPreset.all) { preset in
                            Button {
                                viewModel.addFromPreset(preset)
                            } label: {
                                Text("\(preset.dishName) · \(preset.minutes)m")
                                    .font(.caption.bold())
                                    .foregroundStyle(Color("AppTextPrimary"))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color("AppPrimary").opacity(0.45))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                .listRowBackground(Color.clear)
            }

            ForEach(viewModel.timers) { timer in
                TimerListCell(
                    dishName: timer.dishName,
                    remaining: viewModel.displayRemaining(for: timer),
                    total: timer.durationSeconds,
                    isRunning: timer.isRunning,
                    isPaused: timer.isPaused,
                    onPause: { viewModel.togglePause(timer) },
                    onStart: { viewModel.startTimer(timer) },
                    onReset: { viewModel.resetTimer(timer) },
                    onExtend1: { viewModel.extendTimer(timer, by: 1) },
                    onExtend5: { viewModel.extendTimer(timer, by: 5) }
                )
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .contextMenu {
                    Button("Rename") {
                        viewModel.newDishName = timer.dishName
                        viewModel.renamingTimer = timer
                        FeedbackManager.lightTap()
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) { viewModel.deleteTimer(timer) } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    Button { viewModel.resetTimer(timer) } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                    }
                    .tint(Color("AppPrimary"))
                }
            }
        }
        .listStyle(.plain)
        .appScrollScreenStyle()
        .appTabBarSafePadding()
        .onChange(of: scenePhase) { phase in
            if phase == .active { viewModel.tickTimers(isActive: true) }
        }
    }
}

private struct RenameTimerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: DishTimerViewModel
    let timer: DishTimerItem

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                Form {
                    TextField("Dish name", text: $viewModel.newDishName)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .shake(trigger: viewModel.shakeTrigger)
                    if let error = viewModel.addError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                }
                .appScrollScreenStyle()
                .navigationTitle("Rename Timer")
                .navigationBarTitleDisplayMode(.inline)
                .appNavigationChrome()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            if viewModel.renameTimer(timer, name: viewModel.newDishName) { dismiss() }
                        }
                        .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { viewModel.newDishName = timer.dishName }
    }
}

private struct AddTimerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: DishTimerViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()
                Form {
                    Section(header: Text("Quick Presets").foregroundStyle(Color("AppTextSecondary"))) {
                        ForEach(TimerPreset.all) { preset in
                            Button {
                                viewModel.newDishName = preset.dishName
                                viewModel.newDurationMinutes = preset.minutes
                                FeedbackManager.lightTap()
                            } label: {
                                HStack {
                                    Text(preset.dishName).foregroundStyle(Color("AppTextPrimary"))
                                    Spacer()
                                    Text("\(preset.minutes) min").foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                        }
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section {
                        TextField("Dish name", text: $viewModel.newDishName)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .shake(trigger: viewModel.shakeTrigger)
                        if let error = viewModel.addError {
                            Text(error).font(.caption).foregroundStyle(.red)
                        }
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section(header: Text("Duration (minutes)").foregroundStyle(Color("AppTextSecondary"))) {
                        Picker("Minutes", selection: $viewModel.newDurationMinutes) {
                            ForEach([1, 3, 5, 10, 15, 20, 30, 45, 60, 90, 120], id: \.self) { m in
                                Text("\(m) min").tag(m)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: 120)
                    }
                    .listRowBackground(Color("AppSurface"))
                }
                .appScrollScreenStyle()
                .navigationTitle("New Timer")
                .navigationBarTitleDisplayMode(.inline)
                .appNavigationChrome()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            if viewModel.addTimer() { dismiss() }
                        }
                        .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
