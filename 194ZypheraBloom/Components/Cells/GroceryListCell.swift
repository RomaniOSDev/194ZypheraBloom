import SwiftUI

struct GroceryListCell: View {
    let item: GroceryItem
    let onToggle: () -> Void

    private var stripeColor: Color {
        switch item.category {
        case .produce: return Color("AppAccent")
        case .dairy: return Color("AppTextPrimary")
        case .bakery: return Color("AppPrimary")
        case .meat: return Color("AppPrimary").opacity(0.8)
        case .pantry: return Color("AppTextSecondary")
        case .frozen: return Color("AppAccent").opacity(0.7)
        case .other: return Color("AppSurface")
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(stripeColor)
                .frame(width: 4)
                .padding(.vertical, 6)

            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(item.isCompleted ? Color("AppAccent") : Color("AppTextSecondary").opacity(0.5), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    if item.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppAccent"))
                    }
                }
                .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .strikethrough(item.isCompleted, color: Color("AppTextSecondary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(item.category.rawValue)
                    .font(.caption2.bold())
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.vertical, 4)

            Spacer()
        }
        .appCard(highlighted: item.isCompleted, padding: 10)
        .opacity(item.isCompleted ? 0.82 : 1)
    }
}

struct GroceryHeaderBar: View {
    let remaining: Int
    let total: Int

    var body: some View {
        HStack(spacing: 12) {
            ProgressRingView(progress: total == 0 ? 0 : Double(total - remaining) / Double(total), lineWidth: 5)
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(remaining) items left")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("\(total - remaining) of \(total) done")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            Spacer()
        }
        .appCard(padding: 14, elevation: .raised)
    }
}

struct ProgressRingView: View {
    let progress: Double
    var lineWidth: CGFloat = 6

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color("AppBackground").opacity(0.6), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color("AppTextPrimary"))
        }
    }
}
