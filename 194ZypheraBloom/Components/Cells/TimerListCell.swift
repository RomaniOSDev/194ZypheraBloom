import SwiftUI

struct TimerListCell: View {
    let dishName: String
    let remaining: Int
    let total: Int
    let isRunning: Bool
    let isPaused: Bool
    let onPause: () -> Void
    let onStart: () -> Void
    let onReset: () -> Void
    let onExtend1: () -> Void
    let onExtend5: () -> Void

    private var progress: Double {
        guard total > 0 else { return 0 }
        return 1 - (Double(remaining) / Double(total))
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                ProgressRingView(progress: progress, lineWidth: 7)
                    .frame(width: 78, height: 78)
                VStack(spacing: 0) {
                    Text(DishTimerViewModel.formatTime(remaining))
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(remaining <= 10 ? Color("AppAccent") : Color("AppTextPrimary"))
                        .monospacedDigit()
                    if isRunning && !isPaused {
                        Text("LIVE")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(Color("AppAccent"))
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(dishName)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                HStack(spacing: 8) {
                    TimerChipButton(title: isRunning && !isPaused ? "Pause" : "Start", primary: true, action: isRunning && !isPaused ? onPause : onStart)
                    TimerChipButton(title: "Reset", primary: false, action: onReset)
                }
                HStack(spacing: 8) {
                    TimerChipButton(title: "+1m", primary: false, action: onExtend1)
                    TimerChipButton(title: "+5m", primary: false, action: onExtend5)
                }
            }
        }
        .appCard(highlighted: isRunning && !isPaused, padding: 14)
    }
}

struct TimerChipButton: View {
    let title: String
    let primary: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            FeedbackManager.lightTap()
            action()
        }) {
            Text(title)
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(minHeight: 36)
                .background(
                    Group {
                        if primary {
                            ZStack {
                                AppDepthStyle.accentGradient
                                LinearGradient(
                                    colors: [Color("AppTextPrimary").opacity(0.16), Color.clear],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            }
                        } else {
                            ZStack {
                                AppDepthStyle.surfaceGradient
                                AppDepthStyle.topSheen(highlighted: false)
                            }
                        }
                    }
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(Color("AppPrimary").opacity(primary ? 0.35 : 0.28), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct TimerPresetCell: View {
    let preset: TimerPreset
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: "timer")
                    .foregroundStyle(Color("AppAccent"))
                Text(preset.dishName)
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("\(preset.minutes) min")
                    .font(.caption2)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .appCard(padding: 10)
        }
        .buttonStyle(.plain)
    }
}
