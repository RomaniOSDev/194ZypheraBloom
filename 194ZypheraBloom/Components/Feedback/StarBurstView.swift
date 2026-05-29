import SwiftUI

struct StarBurstView: View {
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0

    var body: some View {
        Image(systemName: "star.fill")
            .font(.title)
            .foregroundStyle(Color("AppAccent"))
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    scale = 1.4
                    opacity = 1
                }
                withAnimation(.easeOut(duration: 0.35).delay(0.35)) {
                    opacity = 0
                    scale = 0.8
                }
            }
    }
}
