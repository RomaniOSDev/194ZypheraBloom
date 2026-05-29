import SwiftUI

struct ConfettiView: View {
    private let particleCount = 24
    @State private var animate = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<particleCount, id: \.self) { index in
                    ConfettiParticle(
                        index: index,
                        size: geo.size,
                        animate: animate
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            animate = true
        }
    }
}

private struct ConfettiParticle: View {
    let index: Int
    let size: CGSize
    let animate: Bool

    private var xOffset: CGFloat {
        CGFloat.random(in: -size.width / 2...size.width / 2)
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(index.isMultiple(of: 2) ? Color("AppPrimary") : Color("AppAccent"))
            .frame(width: 8, height: 12)
            .offset(
                x: animate ? xOffset : 0,
                y: animate ? size.height * 0.5 : -20
            )
            .opacity(animate ? 0 : 1)
            .rotationEffect(.degrees(animate ? Double(index * 15) : 0))
            .animation(
                .easeOut(duration: 1.2).delay(Double(index) * 0.02),
                value: animate
            )
    }
}
