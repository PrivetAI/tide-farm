import SwiftUI

// A compact tide gauge: animated wave fill rising/falling with tideLevel.
struct TideGaugeView: View {
    let tideLevel: Double   // value field -> redraws
    let rising: Bool
    let yieldMultiplier: Double
    let animPhase: Double

    var body: some View {
        GeometryReader { geo in
            let screenSize = geo.size   // parent-passed; gauge wave anchored here
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(TideTheme.cardAlt)

                // wave fill
                Canvas { ctx, _ in
                    let w = screenSize.width
                    let h = screenSize.height
                    let fillTop = h * (1 - CGFloat(tideLevel)) * 0.92 + h * 0.04
                    var p = Path()
                    p.move(to: CGPoint(x: 0, y: fillTop))
                    var x: CGFloat = 0
                    let amp = h * 0.018
                    while x <= w {
                        let y = fillTop + sin(x / 26 + animPhase * 1.6) * amp
                        p.addLine(to: CGPoint(x: x, y: y))
                        x += 2
                    }
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.closeSubpath()
                    ctx.fill(p, with: .linearGradient(
                        Gradient(colors: [TideTheme.waterLight, TideTheme.waterMid]),
                        startPoint: CGPoint(x: 0, y: fillTop),
                        endPoint: CGPoint(x: 0, y: h)))
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // labels
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(phaseName)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(tideLevel > 0.45 ? TideTheme.textOnAccent : TideTheme.textPrimary)
                        Text(rising ? "Flooding" : "Ebbing")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor((tideLevel > 0.45 ? TideTheme.foam : TideTheme.textSecondary).opacity(0.9))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("Yield")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundColor((tideLevel > 0.45 ? TideTheme.foam : TideTheme.textSecondary).opacity(0.9))
                        Text(TideFormat.multiplier(yieldMultiplier))
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundColor(tideLevel > 0.45 ? TideTheme.textOnAccent : TideTheme.accent)
                    }
                }
                .padding(.horizontal, 14)
            }
        }
    }

    private var phaseName: String {
        TidePhase.phaseName(level: tideLevel, rising: rising)
    }
}
