import SwiftUI

struct RecipeListCell: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: 14) {
            RecipeThumbnailView(title: recipe.title, size: 76)

            VStack(alignment: .leading, spacing: 8) {
                Text(recipe.title)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                HStack(spacing: 8) {
                    MetaBadge(icon: "clock.fill", text: "\(recipe.cookTimeMinutes) min")
                    MetaBadge(icon: "person.2.fill", text: "\(recipe.defaultPortions)p")
                }

                if !recipe.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(recipe.tags.prefix(3)) { tag in
                                Text(tag.rawValue)
                                    .font(.caption2.bold())
                                    .foregroundStyle(Color("AppTextPrimary"))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color("AppPrimary").opacity(0.35))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }

            Spacer(minLength: 4)

            VStack(spacing: 10) {
                if recipe.isFavorite {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(Color("AppAccent"))
                        .font(.body)
                }
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .appCard(highlighted: recipe.isFavorite, padding: 12)
    }
}

struct RecipeThumbnailView: View {
    let title: String
    var size: CGFloat = 72

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
                .frame(width: size + 6, height: size + 6)
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color("AppSurface"), Color("AppPrimary").opacity(0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
            VStack(spacing: 4) {
                Image(systemName: "fork.knife")
                    .font(.system(size: size * 0.22))
                    .foregroundStyle(Color("AppAccent"))
                Text(String(title.prefix(1)).uppercased())
                    .font(.system(size: size * 0.24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary").opacity(0.45))
            }
        }
    }
}

struct MetaBadge: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.caption2.bold())
        .foregroundStyle(Color("AppTextSecondary"))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            ZStack {
                Capsule().fill(Color("AppBackground").opacity(0.5))
                Capsule().fill(AppDepthStyle.topSheen(highlighted: false))
            }
        )
        .overlay(Capsule().stroke(Color("AppPrimary").opacity(0.2), lineWidth: 1))
        .clipShape(Capsule())
    }
}

struct RecipeHeroCard: View {
    let recipe: Recipe

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.55), Color("AppSurface"), Color("AppBackground")],
                        startPoint: .topTrailing,
                        endPoint: .bottomLeading
                    )
                )
                .frame(height: 190)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color("AppAccent").opacity(0.35), lineWidth: 1)
                )

            HStack(alignment: .bottom, spacing: 16) {
                RecipeThumbnailView(title: recipe.title, size: 88)
                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.title)
                        .font(.title2.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(2)
                    HStack(spacing: 8) {
                        MetaBadge(icon: "clock.fill", text: "\(recipe.cookTimeMinutes) min")
                        MetaBadge(icon: "list.bullet", text: "\(recipe.steps.count) steps")
                    }
                }
                Spacer()
            }
            .padding(18)
        }
        .appHeroFrame(cornerRadius: 22, highlighted: true)
    }
}

struct ActionTileCell: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Color("AppAccent"))
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .appCard(padding: 10, elevation: .raised)
        }
        .buttonStyle(.plain)
    }
}
