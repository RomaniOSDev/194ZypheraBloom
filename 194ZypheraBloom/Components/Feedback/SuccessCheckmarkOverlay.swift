import SwiftUI

struct SuccessCheckmarkOverlay: View {
    @Binding var isVisible: Bool

    var body: some View {
        if isVisible {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color("AppAccent"))
                .transition(.scale.combined(with: .opacity))
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isVisible = false
                        }
                    }
                }
        }
    }
}

struct PulseAccentModifier: ViewModifier {
    @Binding var pulse: Bool

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("AppAccent").opacity(pulse ? 0.35 : 0))
                    .animation(.easeInOut(duration: 0.4), value: pulse)
            )
            .onChange(of: pulse) { active in
                if active {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        pulse = false
                    }
                }
            }
    }
}
