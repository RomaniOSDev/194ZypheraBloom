import Foundation

struct DishTimerItem: Identifiable, Codable, Equatable {
    let id: String
    var dishName: String
    var durationSeconds: Int
    var remainingSeconds: Int
    var isRunning: Bool
    var isPaused: Bool
    var startedAt: Date?

    init(
        id: String = UUID().uuidString,
        dishName: String,
        durationSeconds: Int,
        remainingSeconds: Int? = nil,
        isRunning: Bool = false,
        isPaused: Bool = false,
        startedAt: Date? = nil
    ) {
        self.id = id
        self.dishName = dishName
        self.durationSeconds = durationSeconds
        self.remainingSeconds = remainingSeconds ?? durationSeconds
        self.isRunning = isRunning
        self.isPaused = isPaused
        self.startedAt = startedAt
    }
}
