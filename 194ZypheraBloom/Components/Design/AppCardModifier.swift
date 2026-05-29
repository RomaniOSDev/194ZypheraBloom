import SwiftUI

struct AppCardModifier: ViewModifier {
    var cornerRadius: CGFloat = AppDepthStyle.cardCornerRadius
    var highlighted: Bool = false
    var padding: CGFloat = 14
    var elevation: AppCardElevation = .flat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                AppSurfaceBackground(cornerRadius: cornerRadius, highlighted: highlighted)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppDepthStyle.borderGradient(highlighted: highlighted), lineWidth: highlighted ? 1.5 : 1)
            )
            .appDepthShadow(elevation: elevation, highlighted: highlighted)
    }
}

extension View {
    func appCard(
        cornerRadius: CGFloat = AppDepthStyle.cardCornerRadius,
        highlighted: Bool = false,
        padding: CGFloat = 14,
        elevation: AppCardElevation = .flat
    ) -> some View {
        modifier(AppCardModifier(cornerRadius: cornerRadius, highlighted: highlighted, padding: padding, elevation: elevation))
    }
}

struct EmptyStatePanel: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AppPrimary").opacity(0.4), Color("AppSurface")],
                            center: .center,
                            startRadius: 8,
                            endRadius: 56
                        )
                    )
                    .frame(width: 96, height: 96)
                    .overlay(
                        Circle()
                            .stroke(AppDepthStyle.borderGradient(highlighted: true), lineWidth: 1)
                    )
                Image(systemName: icon)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(Color("AppAccent"))
            }
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
            }
        }
        .padding(24)
        .appCard(highlighted: true, padding: 20, elevation: .floating)
        .padding(.horizontal, 20)
    }
}

struct SectionHeaderBar: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(AppDepthStyle.accentGradient)
                .frame(width: 4, height: 20)
                .shadow(color: Color("AppPrimary").opacity(0.35), radius: 3, y: 1)

            Text(title)
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))

            Spacer()

            if let trailing {
                Text(trailing)
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppAccent"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color("AppPrimary").opacity(0.18))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(Color("AppPrimary").opacity(0.28), lineWidth: 1)
                    )
            }
        }
    }
}

struct StatsSummaryCard: View {
    let metrics: [(value: String, label: String, icon: String)]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(Array(metrics.enumerated()), id: \.offset) { _, metric in
                VStack(spacing: 6) {
                    Image(systemName: metric.icon)
                        .font(.caption)
                        .foregroundStyle(Color("AppPrimary"))
                    Text(metric.value)
                        .font(.title3.bold())
                        .foregroundStyle(Color("AppAccent"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(metric.label)
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color("AppBackground").opacity(0.55),
                                        Color("AppSurface").opacity(0.35)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppDepthStyle.topSheen(highlighted: false))
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color("AppPrimary").opacity(0.18), lineWidth: 1)
                )
            }
        }
        .appCard(highlighted: true, padding: 16, elevation: .raised)
    }
}

struct FilterChipCell: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isSelected ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    Group {
                        if isSelected {
                            ZStack {
                                AppDepthStyle.accentGradient
                                LinearGradient(
                                    colors: [Color("AppTextPrimary").opacity(0.18), Color.clear],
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
                    Capsule()
                        .stroke(Color("AppPrimary").opacity(isSelected ? 0.45 : 0.22), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(AppDepthStyle.accentGradient)
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color("AppTextPrimary").opacity(0.22), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                Image(systemName: icon)
                    .font(.title2.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .frame(width: 58, height: 58)
            .overlay(
                Circle()
                    .stroke(Color("AppTextPrimary").opacity(0.22), lineWidth: 1)
            )
            .compositingGroup()
            .shadow(color: Color("AppPrimary").opacity(0.42), radius: 10, y: 5)
        }
    }
}
