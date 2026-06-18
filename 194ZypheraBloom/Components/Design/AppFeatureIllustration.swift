import SwiftUI

enum AppIllustrationStyle {
    case weeklyBloom
    case weeknightPicks
    case prepAndSwaps
    case recipes
    case mealPlan
    case grocery
    case dashboard
}

struct AppFeatureIllustration: View {
    let style: AppIllustrationStyle
    var cornerRadius: CGFloat = 20

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                backgroundLayer(in: geometry.size)
                accentOrbs(in: geometry.size)
                iconCluster(in: geometry.size)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(AppDepthStyle.borderGradient(highlighted: true), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func backgroundLayer(in size: CGSize) -> some View {
        switch style {
        case .weeklyBloom:
            LinearGradient(
                colors: [Color("AppPrimary").opacity(0.75), Color("AppSurface"), Color("AppBackground")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .weeknightPicks:
            LinearGradient(
                colors: [Color("AppAccent").opacity(0.45), Color("AppPrimary").opacity(0.35), Color("AppBackground")],
                startPoint: .top,
                endPoint: .bottom
            )
        case .prepAndSwaps:
            LinearGradient(
                colors: [Color("AppSurface"), Color("AppPrimary").opacity(0.5), Color("AppBackground").opacity(0.9)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
        case .recipes:
            LinearGradient(
                colors: [Color("AppPrimary").opacity(0.6), Color("AppSurface"), Color("AppBackground")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mealPlan:
            LinearGradient(
                colors: [Color("AppAccent").opacity(0.35), Color("AppPrimary").opacity(0.45), Color("AppBackground")],
                startPoint: .top,
                endPoint: .bottom
            )
        case .grocery:
            LinearGradient(
                colors: [Color("AppSurface"), Color("AppPrimary").opacity(0.55), Color("AppBackground")],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .dashboard:
            LinearGradient(
                colors: [Color("AppPrimary").opacity(0.7), Color("AppAccent").opacity(0.25), Color("AppBackground")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    @ViewBuilder
    private func accentOrbs(in size: CGSize) -> some View {
        Circle()
            .fill(Color("AppAccent").opacity(0.18))
            .frame(width: size.width * 0.42)
            .offset(x: size.width * 0.28, y: -size.height * 0.18)
        Circle()
            .fill(Color("AppPrimary").opacity(0.22))
            .frame(width: size.width * 0.34)
            .offset(x: -size.width * 0.3, y: size.height * 0.22)
    }

    @ViewBuilder
    private func iconCluster(in size: CGSize) -> some View {
        let primary = primarySymbol
        let secondary = secondarySymbol
        VStack(spacing: size.height * 0.08) {
            Image(systemName: primary)
                .font(.system(size: min(size.width, size.height) * 0.22, weight: .semibold))
                .foregroundStyle(Color("AppAccent"))
                .shadow(color: Color("AppPrimary").opacity(0.35), radius: 8, y: 4)
            HStack(spacing: size.width * 0.1) {
                ForEach(secondary, id: \.self) { symbol in
                    Image(systemName: symbol)
                        .font(.system(size: min(size.width, size.height) * 0.11, weight: .bold))
                        .foregroundStyle(Color("AppTextPrimary").opacity(0.85))
                        .frame(width: size.width * 0.16, height: size.width * 0.16)
                        .background(Color("AppSurface").opacity(0.55))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color("AppPrimary").opacity(0.3), lineWidth: 1))
                }
            }
        }
    }

    private var primarySymbol: String {
        switch style {
        case .weeklyBloom: return "leaf.circle.fill"
        case .weeknightPicks: return "fork.knife.circle.fill"
        case .prepAndSwaps: return "arrow.triangle.swap"
        case .recipes: return "book.closed.fill"
        case .mealPlan: return "calendar.circle.fill"
        case .grocery: return "cart.fill"
        case .dashboard: return "sparkles"
        }
    }

    private var secondarySymbol: [String] {
        switch style {
        case .weeklyBloom: return ["flame.fill", "chart.line.uptrend.xyaxis", "star.fill"]
        case .weeknightPicks: return ["leaf.fill", "clock.fill", "heart.fill"]
        case .prepAndSwaps: return ["timer", "arrow.2.squarepath", "list.bullet"]
        case .recipes: return ["tag.fill", "heart.fill", "flame.fill"]
        case .mealPlan: return ["sun.max.fill", "moon.fill", "takeoutbag.and.cup.and.straw.fill"]
        case .grocery: return ["checkmark.circle.fill", "archivebox.fill", "bag.fill"]
        case .dashboard: return ["timer", "calendar", "cart.fill"]
        }
    }
}
