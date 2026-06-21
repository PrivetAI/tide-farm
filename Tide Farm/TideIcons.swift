import SwiftUI

// All icons are drawn from custom Shapes / Canvas. No SF Symbols, no emoji.

struct TideWaveIcon: View {
    var size: CGFloat = 24
    var color: Color = TideTheme.accent
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var p = Path()
            let mid = h * 0.55
            let amp = h * 0.18
            p.move(to: CGPoint(x: 0, y: mid))
            var x: CGFloat = 0
            while x <= w {
                let y = mid + sin(x / w * .pi * 2) * amp
                p.addLine(to: CGPoint(x: x, y: y))
                x += 1
            }
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: max(1.5, size * 0.08), lineCap: .round))

            var p2 = Path()
            let mid2 = h * 0.78
            p2.move(to: CGPoint(x: 0, y: mid2))
            x = 0
            while x <= w {
                let y = mid2 + sin(x / w * .pi * 2 + .pi) * amp * 0.7
                p2.addLine(to: CGPoint(x: x, y: y))
                x += 1
            }
            ctx.stroke(p2, with: .color(color.opacity(0.55)), style: StrokeStyle(lineWidth: max(1.2, size * 0.06), lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}

struct TideShellIcon: View {
    var size: CGFloat = 24
    var color: Color = TideTheme.accent
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var fan = Path()
            let cx = w / 2, by = h * 0.85
            fan.move(to: CGPoint(x: cx, y: by))
            fan.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.4),
                             control: CGPoint(x: w * 0.0, y: h * 0.85))
            fan.addArc(center: CGPoint(x: cx, y: h * 0.4), radius: w * 0.42,
                       startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            fan.addQuadCurve(to: CGPoint(x: cx, y: by),
                             control: CGPoint(x: w, y: h * 0.85))
            fan.closeSubpath()
            ctx.fill(fan, with: .color(color))
            // ribs
            for i in 0...4 {
                var rib = Path()
                let t = CGFloat(i) / 4.0
                let topX = w * 0.12 + t * w * 0.76
                rib.move(to: CGPoint(x: cx, y: by))
                rib.addLine(to: CGPoint(x: topX, y: h * 0.34))
                ctx.stroke(rib, with: .color(TideTheme.card.opacity(0.55)), lineWidth: max(1, size * 0.04))
            }
        }
        .frame(width: size, height: size)
    }
}

struct TideBagIcon: View { // market / coins
    var size: CGFloat = 24
    var color: Color = TideTheme.accent
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let r = CGRect(x: w * 0.18, y: h * 0.3, width: w * 0.64, height: h * 0.6)
            let body = Path(roundedRect: r, cornerRadius: w * 0.16)
            ctx.fill(body, with: .color(color))
            // tie at top
            var tie = Path()
            tie.move(to: CGPoint(x: w * 0.34, y: h * 0.3))
            tie.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.12), control: CGPoint(x: w * 0.34, y: h * 0.12))
            tie.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.3), control: CGPoint(x: w * 0.66, y: h * 0.12))
            ctx.stroke(tie, with: .color(color), lineWidth: max(1.5, size * 0.06))
            // drop mark
            let dot = Path(ellipseIn: CGRect(x: w * 0.43, y: h * 0.48, width: w * 0.14, height: w * 0.18))
            ctx.fill(dot, with: .color(TideTheme.card.opacity(0.6)))
        }
        .frame(width: size, height: size)
    }
}

struct TideBookIcon: View { // almanac
    var size: CGFloat = 24
    var color: Color = TideTheme.accent
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let left = Path(roundedRect: CGRect(x: w * 0.12, y: h * 0.2, width: w * 0.38, height: h * 0.6), cornerRadius: w * 0.04)
            let right = Path(roundedRect: CGRect(x: w * 0.5, y: h * 0.2, width: w * 0.38, height: h * 0.6), cornerRadius: w * 0.04)
            ctx.fill(left, with: .color(color))
            ctx.fill(right, with: .color(color.opacity(0.8)))
            var spine = Path()
            spine.move(to: CGPoint(x: w * 0.5, y: h * 0.2))
            spine.addLine(to: CGPoint(x: w * 0.5, y: h * 0.8))
            ctx.stroke(spine, with: .color(TideTheme.card), lineWidth: max(1, size * 0.04))
            for i in 0..<3 {
                let y = h * (0.34 + Double(i) * 0.14)
                var l = Path(); l.move(to: CGPoint(x: w * 0.18, y: y)); l.addLine(to: CGPoint(x: w * 0.44, y: y))
                ctx.stroke(l, with: .color(TideTheme.card.opacity(0.6)), lineWidth: max(0.8, size * 0.03))
            }
        }
        .frame(width: size, height: size)
    }
}

struct TideGearIcon: View { // settings
    var size: CGFloat = 24
    var color: Color = TideTheme.accent
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let cx = w / 2, cy = h / 2
            let outer = min(w, h) * 0.42
            let inner = outer * 0.6
            var gear = Path()
            let teeth = 8
            for i in 0..<(teeth * 2) {
                let ang = Double(i) / Double(teeth * 2) * 2 * .pi
                let r = i % 2 == 0 ? outer : inner
                let pt = CGPoint(x: cx + cos(ang) * r, y: cy + sin(ang) * r)
                if i == 0 { gear.move(to: pt) } else { gear.addLine(to: pt) }
            }
            gear.closeSubpath()
            ctx.fill(gear, with: .color(color))
            let hole = Path(ellipseIn: CGRect(x: cx - outer * 0.32, y: cy - outer * 0.32, width: outer * 0.64, height: outer * 0.64))
            ctx.fill(hole, with: .color(TideTheme.card))
        }
        .frame(width: size, height: size)
    }
}

struct TidePearlIcon: View {
    var size: CGFloat = 24
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let r = CGRect(x: w * 0.2, y: h * 0.2, width: w * 0.6, height: h * 0.6)
            ctx.fill(Path(ellipseIn: r), with: .radialGradient(
                Gradient(colors: [TideTheme.card, TideTheme.pearl, TideTheme.pearlDeep]),
                center: CGPoint(x: w * 0.4, y: h * 0.38),
                startRadius: 0, endRadius: w * 0.4))
            let g = Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.3, width: w * 0.14, height: w * 0.12))
            ctx.fill(g, with: .color(TideTheme.card.opacity(0.85)))
        }
        .frame(width: size, height: size)
    }
}

struct TideDropIcon: View { // brine drop
    var size: CGFloat = 24
    var color: Color = TideTheme.brine
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var p = Path()
            p.move(to: CGPoint(x: w * 0.5, y: h * 0.1))
            p.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.62), control: CGPoint(x: w * 0.84, y: h * 0.32))
            p.addArc(center: CGPoint(x: w * 0.5, y: h * 0.62), radius: w * 0.36,
                     startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
            p.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.1), control: CGPoint(x: w * 0.16, y: h * 0.32))
            p.closeSubpath()
            ctx.fill(p, with: .linearGradient(
                Gradient(colors: [TideTheme.waterLight, color]),
                startPoint: CGPoint(x: w * 0.5, y: 0),
                endPoint: CGPoint(x: w * 0.5, y: h)))
            let hi = Path(ellipseIn: CGRect(x: w * 0.36, y: h * 0.5, width: w * 0.1, height: w * 0.16))
            ctx.fill(hi, with: .color(TideTheme.foam.opacity(0.7)))
        }
        .frame(width: size, height: size)
    }
}

// Simple chevron for nav rows
struct TideChevron: View {
    var size: CGFloat = 14
    var color: Color = TideTheme.textSecondary
    var body: some View {
        Canvas { ctx, sz in
            var p = Path()
            p.move(to: CGPoint(x: sz.width * 0.35, y: sz.height * 0.2))
            p.addLine(to: CGPoint(x: sz.width * 0.7, y: sz.height * 0.5))
            p.addLine(to: CGPoint(x: sz.width * 0.35, y: sz.height * 0.8))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
    }
}
