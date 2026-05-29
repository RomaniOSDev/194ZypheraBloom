import SwiftUI

struct CustomTabBar: View {
    @Binding var selected: MainTab

    var body: some View {
        HStack(spacing: 6) {
            ForEach(MainTab.allCases, id: \.rawValue) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("AppSurface").opacity(0.82),
                                Color("AppBackground").opacity(0.72)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(AppDepthStyle.topSheen(highlighted: false))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppDepthStyle.borderGradient(highlighted: false), lineWidth: 1)
        )
        .compositingGroup()
        .shadow(color: Color("AppPrimary").opacity(0.22), radius: 14, y: 6)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private func tabButton(_ tab: MainTab) -> some View {
        let isSelected = selected == tab
        return Button {
            FeedbackManager.lightTap()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                selected = tab
            }
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    if isSelected {
                        ZStack {
                            Circle()
                                .fill(AppDepthStyle.accentGradient)
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AppTextPrimary").opacity(0.2), Color.clear],
                                        startPoint: .top,
                                        endPoint: .center
                                    )
                                )
                            Circle()
                                .stroke(Color("AppTextPrimary").opacity(0.2), lineWidth: 1)
                        }
                        .frame(width: 42, height: 42)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isSelected ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                }
                .frame(height: 42)
                Text(tab.title)
                    .font(.system(size: 10, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(isSelected ? Color("AppTextPrimary") : Color("AppTextSecondary"))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
    }
}

enum MainTab: Int, CaseIterable {
    case home
    case recipes
    case kitchen
    case achievements
    case settings

    var title: String {
        switch self {
        case .home: return "Home"
        case .recipes: return "Recipes"
        case .kitchen: return "Kitchen"
        case .achievements: return "Badges"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .recipes: return "book.fill"
        case .kitchen: return "refrigerator.fill"
        case .achievements: return "star.circle.fill"
        case .settings: return "gearshape.fill"
        }
    }
}
