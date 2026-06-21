import SwiftUI

// Tab 2 — tide reading, lifetime stats, and milestone progress.
struct TideAlmanacView: View {
    @EnvironmentObject var game: TideGameModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                tideCard
                statsCard
                header("Milestones")
                ForEach(MilestoneDef.all) { m in
                    milestoneRow(m)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(TideTheme.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private var tideCard: some View {
        TideCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    TideWaveIcon(size: 26)
                    Text(TidePhase.phaseName(level: game.tideLevel, rising: game.tideRising))
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(TideTheme.textPrimary)
                    Spacer()
                    Text(game.tideRising ? "Rising" : "Falling")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(TideTheme.accent)
                }
                row("Tide height", TideFormat.percent(game.tideLevel))
                row("Yield with tide", TideFormat.multiplier(game.effectiveTideMultiplier(level: game.tideLevel)))
                row("Cycle length", "\(Int(TidePhase.cycleSeconds))s")
            }
        }
    }

    private var statsCard: some View {
        TideCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Records")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(TideTheme.textPrimary)
                row("Brine on hand", TideFormat.short(game.brine))
                row("Lifetime Brine", TideFormat.short(game.totalBrineEarned))
                row("Peak Brine held", TideFormat.short(game.peakBrine))
                row("Beds owned", "\(game.totalBedsOwned)")
                row("Pearls", TideFormat.short(game.pearls))
                row("Migrations", "\(game.migrations)")
                row("Hand harvests", "\(game.totalTaps)")
            }
        }
    }

    private func milestoneRow(_ m: MilestoneDef) -> some View {
        let reached = m.isReached(game)
        return TideCard {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(reached ? TideTheme.accent : TideTheme.cardAlt).frame(width: 36, height: 36)
                    if reached {
                        TideCheck()
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(m.title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(reached ? TideTheme.textPrimary : TideTheme.textSecondary)
                    Text(m.detail)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                }
                Spacer()
                Text(reached ? "Done" : "Locked")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(reached ? TideTheme.accent : TideTheme.disabled)
            }
        }
    }

    private func header(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundColor(TideTheme.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(TideTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(TideTheme.textPrimary)
        }
    }
}

// Small custom check glyph (no SF Symbols).
struct TideCheck: View {
    var body: some View {
        Canvas { ctx, sz in
            var p = Path()
            p.move(to: CGPoint(x: sz.width * 0.28, y: sz.height * 0.52))
            p.addLine(to: CGPoint(x: sz.width * 0.44, y: sz.height * 0.68))
            p.addLine(to: CGPoint(x: sz.width * 0.74, y: sz.height * 0.34))
            ctx.stroke(p, with: .color(TideTheme.textOnAccent),
                       style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 20, height: 20)
    }
}
