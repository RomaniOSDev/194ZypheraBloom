import SwiftUI
import UIKit

struct AppBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("AppBackground"),
                    Color("AppSurface").opacity(0.85),
                    Color("AppBackground")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("AppPrimary").opacity(0.32), Color.clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 190
                    )
                )
                .frame(width: 380, height: 380)
                .offset(x: -130, y: -210)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("AppAccent").opacity(0.22), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 170
                    )
                )
                .frame(width: 340, height: 340)
                .offset(x: 150, y: 300)

            LinearGradient(
                colors: [Color("AppTextPrimary").opacity(0.05), Color.clear],
                startPoint: .top,
                endPoint: .center
            )
        }
        .ignoresSafeArea()
    }
}

enum AppScreenBackgroundConfigurator {
    static func applyIfNeeded() {
        UITableView.appearance().backgroundColor = .clear
        UICollectionView.appearance().backgroundColor = .clear
        UIScrollView.appearance().backgroundColor = .clear
    }
}

extension View {
    /// Same layout as HomeView: background layer behind screen content.
    func appScreenZStack() -> some View {
        ZStack {
            AppBackgroundView()
            self
        }
    }

    func appScrollScreenStyle() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.clear)
    }

    func appReadableWidth() -> some View {
        modifier(AppReadableWidthModifier())
    }

    func appTabBarSafePadding() -> some View {
        modifier(AppTabBarSafePaddingModifier())
    }
}

enum AppLayoutMetrics {
    static let readableMaxWidth: CGFloat = 720
    static let tabBarClearance: CGFloat = 100
    static let fabSize: CGFloat = 58
    static let iPadHorizontalPadding: CGFloat = 48
    static let iPadOnboardingHeroHeight: CGFloat = 340
}

struct AppReadableWidthModifier: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    func body(content: Content) -> some View {
        if horizontalSizeClass == .regular {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, AppLayoutMetrics.iPadHorizontalPadding)
        } else {
            content
        }
    }
}

struct AppTabBarSafePaddingModifier: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    func body(content: Content) -> some View {
        content.padding(.bottom, horizontalSizeClass == .regular ? 24 : AppLayoutMetrics.tabBarClearance)
    }
}
