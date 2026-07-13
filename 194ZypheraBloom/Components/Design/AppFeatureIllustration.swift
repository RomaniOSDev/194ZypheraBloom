import SwiftUI

enum AppIllustrationStyle {
    case weeklyBloom
    case weeknightPicks
    case prepAndSwaps
    case recipes
    case mealPlan
    case grocery
    case dashboard

    var imageName: String {
        switch self {
        case .weeklyBloom: return "VisualRhythm"
        case .weeknightPicks: return "VisualTonight"
        case .prepAndSwaps: return "VisualPrep"
        case .recipes: return "VisualDinners"
        case .mealPlan: return "VisualWeek"
        case .grocery: return "VisualShop"
        case .dashboard: return "TonightHero"
        }
    }
}

enum RecipeVisualCatalog {
    static let dishImages = ["VisualDishA", "VisualDishB", "VisualDishC", "VisualDishD"]

    static func imageName(for recipeID: String) -> String {
        let hash = recipeID.unicodeScalars.reduce(0) { ($0 &+ Int($1.value)) }
        return dishImages[abs(hash) % dishImages.count]
    }

    static func imageName(forTitle title: String) -> String {
        let hash = title.unicodeScalars.reduce(0) { ($0 &+ Int($1.value)) }
        return dishImages[abs(hash) % dishImages.count]
    }
}

struct AppFeatureIllustration: View {
    let style: AppIllustrationStyle
    var cornerRadius: CGFloat = 20
    var showsIconOverlay: Bool = true

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image(style.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                LinearGradient(
                    colors: [
                        Color("AppPrimary").opacity(0.18),
                        Color.clear,
                        Color("AppBackground").opacity(0.55)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottom
                )

                if showsIconOverlay {
                    accentOrbs(in: geometry.size)
                    iconCluster(in: geometry.size)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(AppDepthStyle.borderGradient(highlighted: true), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func accentOrbs(in size: CGSize) -> some View {
        Circle()
            .fill(Color("AppAccent").opacity(0.12))
            .frame(width: size.width * 0.34)
            .offset(x: size.width * 0.3, y: -size.height * 0.2)
    }

    @ViewBuilder
    private func iconCluster(in size: CGSize) -> some View {
        let primary = primarySymbol
        VStack(spacing: size.height * 0.06) {
            Image(systemName: primary)
                .font(.system(size: min(size.width, size.height) * 0.16, weight: .semibold))
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(14)
                .background(Color("AppBackground").opacity(0.35))
                .clipShape(Circle())
                .overlay(Circle().stroke(Color("AppPrimary").opacity(0.35), lineWidth: 1))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private var primarySymbol: String {
        switch style {
        case .weeklyBloom: return "leaf.circle.fill"
        case .weeknightPicks: return "moon.stars.fill"
        case .prepAndSwaps: return "timer"
        case .recipes: return "fork.knife"
        case .mealPlan: return "calendar"
        case .grocery: return "cart.fill"
        case .dashboard: return "sparkles"
        }
    }
}
