import SwiftUI

enum AppCardElevation {
    /// Lists and grids — gradient volume only, no shadow.
    case flat
    /// Summary cards, headers — one composited shadow.
    case raised
    /// Hero blocks, empty states, FAB — stronger single shadow.
    case floating
}

enum AppDepthStyle {
    static let cardCornerRadius: CGFloat = 18

    static var surfaceGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color("AppSurface"),
                Color("AppSurface").opacity(0.9),
                Color("AppBackground").opacity(0.5)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [Color("AppPrimary"), Color("AppAccent")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func borderGradient(highlighted: Bool) -> LinearGradient {
        LinearGradient(
            colors: [
                Color("AppPrimary").opacity(highlighted ? 0.72 : 0.3),
                Color("AppAccent").opacity(highlighted ? 0.48 : 0.12)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func topSheen(highlighted: Bool) -> LinearGradient {
        LinearGradient(
            colors: [
                Color("AppTextPrimary").opacity(highlighted ? 0.14 : 0.07),
                Color.clear
            ],
            startPoint: .top,
            endPoint: .center
        )
    }

    static func bottomShade() -> LinearGradient {
        LinearGradient(
            colors: [Color.clear, Color("AppBackground").opacity(0.2)],
            startPoint: .center,
            endPoint: .bottom
        )
    }

    static func shadow(for elevation: AppCardElevation, highlighted: Bool) -> (color: Color, radius: CGFloat, y: CGFloat)? {
        switch elevation {
        case .flat:
            return nil
        case .raised:
            return (Color("AppPrimary").opacity(highlighted ? 0.22 : 0.15), highlighted ? 9 : 7, 4)
        case .floating:
            return (Color("AppPrimary").opacity(highlighted ? 0.3 : 0.24), highlighted ? 12 : 10, 6)
        }
    }
}

struct AppSurfaceBackground: View {
    let cornerRadius: CGFloat
    let highlighted: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppDepthStyle.surfaceGradient)
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppDepthStyle.topSheen(highlighted: highlighted))
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppDepthStyle.bottomShade())
        }
    }
}

extension View {
    func appNavigationChrome() -> some View {
        toolbarBackground(
            LinearGradient(
                colors: [
                    Color("AppSurface").opacity(0.97),
                    Color("AppBackground").opacity(0.9)
                ],
                startPoint: .top,
                endPoint: .bottom
            ),
            for: .navigationBar
        )
        .toolbarBackground(.visible, for: .navigationBar)
    }

    func appHeroFrame(cornerRadius: CGFloat = 22, highlighted: Bool = false) -> some View {
        clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppDepthStyle.borderGradient(highlighted: highlighted), lineWidth: highlighted ? 1.5 : 1)
            )
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppDepthStyle.topSheen(highlighted: highlighted))
                    .frame(height: 52)
                    .allowsHitTesting(false)
            }
            .compositingGroup()
            .shadow(
                color: Color("AppPrimary").opacity(highlighted ? 0.28 : 0.2),
                radius: highlighted ? 11 : 9,
                y: 5
            )
    }

    @ViewBuilder
    func appDepthShadow(elevation: AppCardElevation, highlighted: Bool = false) -> some View {
        if let shadow = AppDepthStyle.shadow(for: elevation, highlighted: highlighted) {
            compositingGroup()
                .shadow(color: shadow.color, radius: shadow.radius, y: shadow.y)
        } else {
            self
        }
    }
}
