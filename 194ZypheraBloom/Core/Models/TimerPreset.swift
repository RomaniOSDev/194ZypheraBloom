import Foundation

struct TimerPreset: Identifiable {
    let id: String
    let dishName: String
    let minutes: Int

    static let all: [TimerPreset] = [
        TimerPreset(id: "pasta", dishName: "Pasta", minutes: 10),
        TimerPreset(id: "rice", dishName: "Rice", minutes: 18),
        TimerPreset(id: "eggs", dishName: "Soft Eggs", minutes: 6),
        TimerPreset(id: "steak", dishName: "Steak Rest", minutes: 5)
    ]
}
