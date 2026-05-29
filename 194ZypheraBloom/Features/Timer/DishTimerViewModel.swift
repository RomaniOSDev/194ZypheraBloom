import Combine
import Foundation
import SwiftUI

final class DishTimerViewModel: ObservableObject {
    @Published var showAddSheet = false
    @Published var showConfetti = false
    @Published var renamingTimer: DishTimerItem?

    @Published var newDishName = ""
    @Published var newDurationMinutes = 5
    @Published var addError: String?
    @Published var shakeTrigger = 0

    private var store: AppStorage?
    private var completedIDs = Set<String>()

    func bind(store: AppStorage) {
        self.store = store
    }

    var timers: [DishTimerItem] {
        store?.activeTimers ?? []
    }

    var isEmpty: Bool {
        timers.isEmpty
    }

    func addTimer() -> Bool {
        let name = newDishName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            addError = "Dish name is required."
            shakeTrigger += 1
            FeedbackManager.warning()
            return false
        }
        guard newDurationMinutes > 0 else {
            addError = "Duration must be at least one minute."
            shakeTrigger += 1
            FeedbackManager.warning()
            return false
        }
        guard let store else { return false }
        let seconds = newDurationMinutes * 60
        let timer = DishTimerItem(dishName: name, durationSeconds: seconds)
        store.activeTimers.append(timer)
        store.recordMeaningfulActivity()
        FeedbackManager.success()
        newDishName = ""
        newDurationMinutes = 5
        addError = nil
        return true
    }

    func deleteTimer(_ timer: DishTimerItem) {
        store?.activeTimers.removeAll { $0.id == timer.id }
        FeedbackManager.lightTap()
    }

    func resetTimer(_ timer: DishTimerItem) {
        guard let store,
              let index = store.activeTimers.firstIndex(where: { $0.id == timer.id }) else { return }
        store.activeTimers[index].remainingSeconds = store.activeTimers[index].durationSeconds
        store.activeTimers[index].isRunning = false
        store.activeTimers[index].isPaused = false
        store.activeTimers[index].startedAt = nil
        FeedbackManager.lightTap()
    }

    func togglePause(_ timer: DishTimerItem) {
        guard let store,
              let index = store.activeTimers.firstIndex(where: { $0.id == timer.id }) else { return }
        var item = store.activeTimers[index]
        if item.isRunning && !item.isPaused {
            item.remainingSeconds = displayRemaining(for: item)
            item.isPaused = true
            item.isRunning = false
            item.startedAt = nil
        } else {
            item.isRunning = true
            item.isPaused = false
            item.startedAt = Date()
        }
        store.activeTimers[index] = item
        FeedbackManager.lightTap()
    }

    func startTimer(_ timer: DishTimerItem) {
        guard let store,
              let index = store.activeTimers.firstIndex(where: { $0.id == timer.id }) else { return }
        store.activeTimers[index].isRunning = true
        store.activeTimers[index].isPaused = false
        store.activeTimers[index].startedAt = Date()
        FeedbackManager.mediumImpact()
    }

    func renameTimer(_ timer: DishTimerItem, name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            addError = "Dish name is required."
            shakeTrigger += 1
            FeedbackManager.warning()
            return false
        }
        guard let store,
              let index = store.activeTimers.firstIndex(where: { $0.id == timer.id }) else { return false }
        store.activeTimers[index].dishName = trimmed
        FeedbackManager.success()
        return true
    }

    func tickTimers(isActive: Bool) {
        guard isActive, let store else { return }
        for timer in store.activeTimers {
            guard timer.isRunning, !timer.isPaused else { continue }
            let remaining = displayRemaining(for: timer)
            if remaining == 0 {
                if let index = store.activeTimers.firstIndex(where: { $0.id == timer.id }) {
                    store.activeTimers[index].isRunning = false
                    store.activeTimers[index].isPaused = false
                    store.activeTimers[index].startedAt = nil
                    store.activeTimers[index].remainingSeconds = 0
                }
                handleCompletion(timer: timer)
            }
        }
    }

    private func handleCompletion(timer: DishTimerItem) {
        guard !completedIDs.contains(timer.id) else { return }
        completedIDs.insert(timer.id)
        store?.finishTimer()
        FeedbackManager.mediumImpact()
        FeedbackManager.timerCompleteSound()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        showConfetti = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.showConfetti = false
            self?.completedIDs.remove(timer.id)
        }
    }

    func displayRemaining(for timer: DishTimerItem) -> Int {
        guard timer.isRunning, !timer.isPaused, let started = timer.startedAt else {
            return timer.remainingSeconds
        }
        let elapsed = Int(Date().timeIntervalSince(started))
        return max(0, timer.remainingSeconds - elapsed)
    }

    func addFromPreset(_ preset: TimerPreset) {
        guard let store else { return }
        let seconds = preset.minutes * 60
        let timer = DishTimerItem(dishName: preset.dishName, durationSeconds: seconds)
        store.activeTimers.append(timer)
        store.recordMeaningfulActivity()
        FeedbackManager.success()
    }

    func extendTimer(_ timer: DishTimerItem, by minutes: Int) {
        guard let store,
              let index = store.activeTimers.firstIndex(where: { $0.id == timer.id }) else { return }
        let added = minutes * 60
        if store.activeTimers[index].isRunning, !store.activeTimers[index].isPaused,
           let started = store.activeTimers[index].startedAt {
            let elapsed = Int(Date().timeIntervalSince(started))
            store.activeTimers[index].remainingSeconds = max(0, store.activeTimers[index].remainingSeconds - elapsed)
            store.activeTimers[index].startedAt = Date()
        }
        store.activeTimers[index].remainingSeconds += added
        store.activeTimers[index].durationSeconds += added
        FeedbackManager.lightTap()
    }

    static func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
