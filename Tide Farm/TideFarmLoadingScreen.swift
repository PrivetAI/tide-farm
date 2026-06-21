import SwiftUI

struct TideFarmLoadingScreen: View {
    @State private var phase: Double = 0

    var body: some View {
        GeometryReader { geo in
            let screenSize = geo.size
            ZStack {
                LinearGradient(colors: [TideTheme.skyTop, TideTheme.skyBottom],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                // animated wave band anchored to screenSize (not Canvas closure size)
                Canvas { ctx, _ in
                    let w = screenSize.width
                    let h = screenSize.height
                    var wave = Path()
                    let baseY = h * 0.62
                    let amp = h * 0.03
                    wave.move(to: CGPoint(x: 0, y: baseY))
                    var x: CGFloat = 0
                    while x <= w {
                        let y = baseY + sin(x / 90 + phase) * amp
                        wave.addLine(to: CGPoint(x: x, y: y))
                        x += 2
                    }
                    wave.addLine(to: CGPoint(x: w, y: h))
                    wave.addLine(to: CGPoint(x: 0, y: h))
                    wave.closeSubpath()
                    ctx.fill(wave, with: .linearGradient(
                        Gradient(colors: [TideTheme.waterLight, TideTheme.waterDeep]),
                        startPoint: CGPoint(x: 0, y: baseY),
                        endPoint: CGPoint(x: 0, y: h)))
                }
                .ignoresSafeArea()

                VStack(spacing: 18) {
                    TideWaveIcon(size: 72, color: TideTheme.accent)
                    Text("Tide Farm")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(TideTheme.textPrimary)
                    Text("Tending the shore...")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                }
                .offset(y: -screenSize.height * 0.08)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                phase = .pi * 4
            }
        }
    }
}
