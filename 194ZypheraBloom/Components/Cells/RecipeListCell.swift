import SwiftUI

struct RecipeListCell: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: 14) {
            RecipeThumbnailView(title: recipe.title, size: 76, recipeID: recipe.id)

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
    var recipeID: String? = nil

    private var imageName: String {
        if let recipeID {
            return RecipeVisualCatalog.imageName(for: recipeID)
        }
        return RecipeVisualCatalog.imageName(forTitle: title)
    }

    var body: some View {
        ZStack {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipped()

            LinearGradient(
                colors: [Color.clear, Color("AppBackground").opacity(0.45)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 2) {
                Spacer()
                Text(String(title.prefix(1)).uppercased())
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .padding(.bottom, 6)
            }
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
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
            Image(RecipeVisualCatalog.imageName(for: recipe.id))
                .resizable()
                .scaledToFill()
                .frame(height: 190)
                .clipped()

            LinearGradient(
                colors: [Color.clear, Color("AppBackground").opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )

            HStack(alignment: .bottom, spacing: 16) {
                RecipeThumbnailView(title: recipe.title, size: 72, recipeID: recipe.id)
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
        .frame(height: 190)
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
