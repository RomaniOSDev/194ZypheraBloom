import SwiftUI
import UIKit

struct CookingModeView: View {
    let recipe: Recipe
    let portions: Int
    @EnvironmentObject private var store: AppStorage
    @Environment(\.dismiss) private var dismiss
    @State private var stepIndex = 0

    private var scaledSteps: [String] { recipe.steps }

    var body: some View {
        ZStack {
            AppBackgroundView()
            VStack(spacing: 24) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(recipe.title)
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .lineLimit(1)
                        Text("Step \(stepIndex + 1) of \(scaledSteps.count)")
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppAccent"))
                    }
                    Spacer()
                    ProgressRingView(
                        progress: scaledSteps.isEmpty ? 0 : Double(stepIndex + 1) / Double(scaledSteps.count),
                        lineWidth: 5
                    )
                    .frame(width: 44, height: 44)
                }
                .appCard(padding: 14, elevation: .raised)
                .padding(.horizontal, 20)

                ScrollView {
                    Text(scaledSteps[stepIndex])
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .frame(maxWidth: .infinity)
                        .appCard(highlighted: true, padding: 24, elevation: .floating)
                        .padding(.horizontal, 20)
                }

                HStack(spacing: 16) {
                    Button("Previous") {
                        FeedbackManager.lightTap()
                        stepIndex = max(0, stepIndex - 1)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(stepIndex == 0)
                    .opacity(stepIndex == 0 ? 0.4 : 1)

                    if stepIndex < scaledSteps.count - 1 {
                        Button("Next") {
                            FeedbackManager.lightTap()
                            stepIndex += 1
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    } else {
                        Button("Finish") { finishCooking() }
                            .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, 20)

                Button("Exit Cooking Mode") {
                    FeedbackManager.lightTap()
                    dismiss()
                }
                .foregroundStyle(Color("AppTextSecondary"))
                .padding(.bottom, 20)
            }
            .padding(.top, 40)
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func finishCooking() {
        store.logCooking(recipe: recipe)
        FeedbackManager.success()
        dismiss()
    }
}
