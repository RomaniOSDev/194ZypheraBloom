import SwiftUI

struct AchievementGridCell: View {
    let achievement: AchievementDefinition
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                isUnlocked ? Color("AppPrimary").opacity(0.45) : Color("AppBackground").opacity(0.5),
                                Color("AppSurface")
                            ],
                            center: .center,
                            startRadius: 4,
                            endRadius: 34
                        )
                    )
                    .frame(width: 64, height: 64)
                Image(systemName: achievement.iconName)
                    .font(.title2)
                    .foregroundStyle(isUnlocked ? Color("AppAccent") : Color("AppTextSecondary").opacity(0.7))
            }

            Text(achievement.title)
                .font(.subheadline.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)

            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)

            if isUnlocked {
                Label("Unlocked", systemImage: "checkmark.seal.fill")
                    .font(.caption2.bold())
                    .foregroundStyle(Color("AppPrimary"))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 168)
        .appCard(highlighted: isUnlocked, padding: 14)
        .opacity(isUnlocked ? 1 : 0.88)
    }
}

struct SettingsListCell: View {
    let icon: String
    let title: String
    var tint: Color = Color("AppPrimary")
    var destructive: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                tint.opacity(destructive ? 0.22 : 0.28),
                                tint.opacity(destructive ? 0.1 : 0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(AppDepthStyle.topSheen(highlighted: false))
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(destructive ? .red : tint)
            }
            .frame(width: 36, height: 36)
            Text(title)
                .font(.body.weight(.medium))
                .foregroundStyle(destructive ? .red : Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .appCard(padding: 0)
    }
}

struct MealPlanDayCell: View {
    let dayLabel: String
    let mealTitle: String
    let hasRecipe: Bool
    let onTap: () -> Void
    let onClear: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(String(dayLabel.prefix(3)).uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppPrimary"))
                Circle()
                    .fill(hasRecipe ? Color("AppAccent") : Color("AppTextSecondary").opacity(0.35))
                    .frame(width: 8, height: 8)
            }
            .frame(width: 44)

            Button(action: onTap) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(dayLabel)
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                        Text(mealTitle.isEmpty ? "Choose a recipe" : mealTitle)
                            .font(.subheadline.bold())
                            .foregroundStyle(mealTitle.isEmpty ? Color("AppTextSecondary") : Color("AppTextPrimary"))
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    Spacer()
                    Image(systemName: hasRecipe ? "book.fill" : "plus.circle.fill")
                        .foregroundStyle(hasRecipe ? Color("AppAccent") : Color("AppPrimary"))
                }
                .appCard(highlighted: hasRecipe, padding: 12)
            }
            .buttonStyle(.plain)

            if let onClear, hasRecipe {
                Button(action: onClear) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color("AppTextSecondary"))
                        .frame(width: 36, height: 36)
                }
            }
        }
    }
}

struct PantryListCell: View {
    let name: String
    let inStock: Bool
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(inStock ? Color("AppPrimary").opacity(0.25) : Color("AppBackground").opacity(0.4))
                        .frame(width: 40, height: 40)
                    Image(systemName: inStock ? "checkmark.seal.fill" : "circle")
                        .foregroundStyle(inStock ? Color("AppAccent") : Color("AppTextSecondary"))
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .strikethrough(!inStock)
                Text(inStock ? "In stock" : "Out of stock")
                    .font(.caption2.bold())
                    .foregroundStyle(inStock ? Color("AppAccent") : Color("AppTextSecondary"))
            }

            Spacer()

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(.red.opacity(0.85))
                    .frame(width: 40, height: 40)
            }
        }
        .appCard(highlighted: inStock, padding: 12)
    }
}

struct CookingLogCell: View {
    let entry: CookingLogEntry

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color("AppPrimary").opacity(0.22))
                    .frame(width: 44, height: 44)
                Image(systemName: "flame.fill")
                    .foregroundStyle(Color("AppAccent"))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.recipeTitle)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(entry.cookedAt, style: .time)
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color("AppPrimary").opacity(0.8))
        }
        .appCard(padding: 12)
    }
}

struct KitchenSegmentBar<T: Hashable & CaseIterable & RawRepresentable>: View where T.RawValue == String, T.AllCases: RandomAccessCollection {
    @Binding var selection: T
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                HStack(spacing: 10) {
                    ForEach(Array(T.allCases), id: \.self) { item in
                        segmentButton(item)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(T.allCases), id: \.self) { item in
                            segmentButton(item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
            }
        }
        .background(
            LinearGradient(
                colors: [Color("AppSurface").opacity(0.45), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color("AppPrimary").opacity(0.12))
                .frame(height: 1)
        }
    }

    private func segmentButton(_ item: T) -> some View {
        Button {
            FeedbackManager.lightTap()
            withAnimation(.easeInOut(duration: 0.25)) {
                selection = item
            }
        } label: {
            Text(item.rawValue)
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(selection == item ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    Group {
                        if selection == item {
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
                    Capsule()
                        .stroke(Color("AppPrimary").opacity(selection == item ? 0 : 0.22), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}
