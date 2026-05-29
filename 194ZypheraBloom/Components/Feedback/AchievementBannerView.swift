import SwiftUI

struct AchievementBannerView: View {
    let achievement: AchievementDefinition
    @State private var offset: CGFloat = -120

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AppPrimary").opacity(0.45), Color("AppSurface")],
                            center: .center,
                            startRadius: 4,
                            endRadius: 24
                        )
                    )
                    .frame(width: 44, height: 44)
                Image(systemName: achievement.iconName)
                    .font(.title3)
                    .foregroundStyle(Color("AppAccent"))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                Text(achievement.title)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppSurfaceBackground(cornerRadius: 14, highlighted: true))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppDepthStyle.borderGradient(highlighted: true), lineWidth: 1)
        )
        .compositingGroup()
        .shadow(color: Color("AppPrimary").opacity(0.28), radius: 10, y: 5)
        .padding(.horizontal, 16)
        .offset(y: offset)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                offset = 56
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    offset = -120
                }
            }
        }
    }
}
