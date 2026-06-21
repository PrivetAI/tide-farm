import SwiftUI

// Animated coastal scene. Canvas size pitfall: all camera/layout math anchored to
// the parent-passed screenSize, NOT the Canvas closure's `size`.
struct TideShoreScene: View {
    let screenSize: CGSize
    let tideLevel: Double      // value-type field -> redraws
    let bedCounts: [Int]
    let animPhase: Double

    var body: some View {
        Canvas { ctx, _ in
            let w = screenSize.width
            let h = screenSize.height

            // --- Sky ---
            ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)),
                     with: .linearGradient(
                        Gradient(colors: [TideTheme.skyTop, TideTheme.skyBottom]),
                        startPoint: CGPoint(x: 0, y: 0),
                        endPoint: CGPoint(x: 0, y: h * 0.7)))

            // sun glow
            let sunR = min(w, h) * 0.16
            let sun = Path(ellipseIn: CGRect(x: w * 0.7 - sunR, y: h * 0.12 - sunR,
                                             width: sunR * 2, height: sunR * 2))
            ctx.fill(sun, with: .radialGradient(
                Gradient(colors: [TideTheme.dawn.opacity(0.8), TideTheme.dawn.opacity(0.0)]),
                center: CGPoint(x: w * 0.7, y: h * 0.12),
                startRadius: 0, endRadius: sunR))

            // --- Sand (full lower band) ---
            let sandTop = h * 0.55
            ctx.fill(Path(CGRect(x: 0, y: sandTop, width: w, height: h - sandTop)),
                     with: .linearGradient(
                        Gradient(colors: [TideTheme.sand, TideTheme.sandDark]),
                        startPoint: CGPoint(x: 0, y: sandTop),
                        endPoint: CGPoint(x: 0, y: h)))

            // --- Water: edge moves with tide ---
            // high tide -> water covers more of the sand; low tide -> recedes
            let waterMin = h * 0.40   // water line at low tide (higher y value = lower)
            let waterMaxY = h * 0.78  // water line at high tide reaches down further
            let waterLineY = waterMaxY - (waterMaxY - h * 0.50) * (1 - tideLevel) - tideLevel * (waterMaxY - waterMin) * 0
            // simpler: interpolate the shoreline y between low and high
            let lowShore = h * 0.52
            let highShore = h * 0.72
            let shoreY = lowShore + (highShore - lowShore) * tideLevel

            var water = Path()
            water.move(to: CGPoint(x: 0, y: shoreY))
            var x: CGFloat = 0
            let amp = h * 0.012
            while x <= w {
                let y = shoreY + sin(x / 70 + animPhase) * amp + sin(x / 33 - animPhase * 1.3) * amp * 0.5
                water.addLine(to: CGPoint(x: x, y: y))
                x += 3
            }
            water.addLine(to: CGPoint(x: w, y: h))
            water.addLine(to: CGPoint(x: 0, y: h))
            water.closeSubpath()
            ctx.fill(water, with: .linearGradient(
                Gradient(colors: [TideTheme.waterLight, TideTheme.waterMid, TideTheme.waterDeep]),
                startPoint: CGPoint(x: 0, y: shoreY),
                endPoint: CGPoint(x: 0, y: h)))
            _ = waterLineY

            // foam line
            var foam = Path()
            x = 0
            foam.move(to: CGPoint(x: 0, y: shoreY))
            while x <= w {
                let y = shoreY + sin(x / 70 + animPhase) * amp + sin(x / 33 - animPhase * 1.3) * amp * 0.5
                foam.addLine(to: CGPoint(x: x, y: y))
                x += 3
            }
            ctx.stroke(foam, with: .color(TideTheme.foam.opacity(0.85)),
                       style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // --- Beds along the sand. Exposed when below shoreline (low tide). ---
            let totalKinds = bedCounts.count
            for kind in 0..<totalKinds {
                let n = bedCounts[kind]
                if n == 0 { continue }
                // each kind sits at a horizontal lane; draw up to a few clusters
                let lane = CGFloat(kind)
                let baseX = w * (0.12 + (lane.truncatingRemainder(dividingBy: 4)) * 0.22)
                let rowOffset = floor(lane / 4) * h * 0.10
                let bedY = lowShore + rowOffset + 18 + (lane.truncatingRemainder(dividingBy: 4)) * 6
                let clusters = min(n, 5)
                let exposed = bedY > shoreY // below the waterline -> on dry sand
                for c in 0..<clusters {
                    let cx = baseX + CGFloat(c) * 14 - 24
                    let cy = bedY + CGFloat((c % 2)) * 6
                    drawBed(ctx: ctx, kind: kind, x: cx, y: cy, exposed: exposed, phase: animPhase, scale: min(w, h) / 700)
                }
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
    }

    private func drawBed(ctx: GraphicsContext, kind: Int, x: CGFloat, y: CGFloat,
                         exposed: Bool, phase: Double, scale: CGFloat) {
        let s = max(0.7, scale) * 18
        let sway = sin(phase * 1.4 + Double(x)) * (exposed ? 1.5 : 3.5)
        let tint = bedColor(kind)
        switch kind % 4 {
        case 0: // kelp - swaying blades
            for b in 0..<3 {
                var blade = Path()
                let bx = x + CGFloat(b) * 4 - 4
                blade.move(to: CGPoint(x: bx, y: y))
                blade.addQuadCurve(to: CGPoint(x: bx + sway, y: y - s),
                                   control: CGPoint(x: bx + sway * 0.5, y: y - s * 0.5))
                ctx.stroke(blade, with: .color(tint), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
        case 1: // clams - little humps
            for b in 0..<2 {
                let r = CGRect(x: x + CGFloat(b) * 8 - 4, y: y - s * 0.3, width: s * 0.6, height: s * 0.4)
                ctx.fill(Path(ellipseIn: r), with: .color(tint))
            }
        case 2: // reef - clustered triangles
            var p = Path()
            p.move(to: CGPoint(x: x - s * 0.4, y: y))
            p.addLine(to: CGPoint(x: x, y: y - s * 0.7))
            p.addLine(to: CGPoint(x: x + s * 0.4, y: y))
            p.closeSubpath()
            ctx.fill(p, with: .color(tint))
        default: // lagoon / shelf - rounded mound
            let r = CGRect(x: x - s * 0.4, y: y - s * 0.5, width: s * 0.8, height: s * 0.5)
            ctx.fill(Path(roundedRect: r, cornerRadius: s * 0.2), with: .color(tint))
        }
    }

    private func bedColor(_ kind: Int) -> Color {
        switch kind {
        case 0: return Color(red: 0.18, green: 0.50, blue: 0.32)
        case 1: return Color(red: 0.62, green: 0.55, blue: 0.46)
        case 2: return TideTheme.coral
        case 3: return Color(red: 0.30, green: 0.42, blue: 0.40)
        case 4: return TideTheme.pearlDeep
        case 5: return Color(red: 0.44, green: 0.56, blue: 0.30)
        case 6: return TideTheme.waterMid
        default: return Color(red: 0.88, green: 0.52, blue: 0.46)
        }
    }
}
