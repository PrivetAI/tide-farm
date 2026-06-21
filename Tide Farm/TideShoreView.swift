import SwiftUI

struct TideShoreView: View {
    @EnvironmentObject var game: TideGameModel
    @State private var animPhase: Double = 0
    @State private var floaters: [TideFloater] = []
    @State private var timerTick = Date()

    private let anim = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let screenSize = geo.size
            ZStack(alignment: .top) {
                TideTheme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // --- Scene + tap target ---
                    ZStack(alignment: .bottom) {
                        TideShoreScene(screenSize: CGSize(width: screenSize.width,
                                                          height: screenSize.height * 0.42),
                                       tideLevel: game.tideLevel,
                                       bedCounts: game.counts,
                                       animPhase: animPhase)
                            .frame(height: screenSize.height * 0.42)
                            .clipped()
                            .contentShape(Rectangle())
                            // iOS 15 has no location-providing tap; a zero-distance drag gives the point.
                            .gesture(DragGesture(minimumDistance: 0).onEnded { value in
                                handleTap(at: value.location)
                            })

                        // floating numbers
                        ForEach(floaters) { f in
                            Text(f.text)
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(TideTheme.brine)
                                .shadow(color: TideTheme.foam, radius: 1)
                                .position(x: f.x, y: f.y - f.age * 40)
                                .opacity(1 - f.age)
                        }

                        Text("Tap the shore to harvest")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(TideTheme.textPrimary.opacity(0.65))
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(Capsule().fill(TideTheme.foam.opacity(0.75)))
                            .padding(.bottom, 8)
                    }
                    .frame(height: screenSize.height * 0.42)

                    // --- HUD + gauge + list ---
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            brineHud
                            TideGaugeView(tideLevel: game.tideLevel,
                                          rising: game.tideRising,
                                          yieldMultiplier: game.effectiveTideMultiplier(level: game.tideLevel),
                                          animPhase: animPhase)
                                .frame(height: 70)

                            ForEach(BedDef.all) { def in
                                TideBedRow(def: def,
                                           count: game.counts[safe: def.id] ?? 0,
                                           cost: game.costFor(bed: def.id),
                                           canAfford: game.brine >= game.costFor(bed: def.id),
                                           perBed: def.baseYield * game.bedMultiplier(def.id) * game.globalMultiplier * game.pearlMultiplier) {
                                    game.buyBed(def.id)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                    }
                }
            }
            .onReceive(anim) { _ in
                animPhase += 0.12
                advanceFloaters()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
    }

    private var brineHud: some View {
        TideCard {
            HStack(spacing: 12) {
                TideDropIcon(size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(TideFormat.short(game.brine))
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundColor(TideTheme.textPrimary)
                    Text("Brine")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("+\(TideFormat.short(game.currentBrinePerSecond))/s")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(TideTheme.brine)
                    Text("pulsing with tide")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                    if game.pearls > 0 {
                        HStack(spacing: 3) {
                            TidePearlIcon(size: 12)
                            Text(TideFormat.multiplier(game.pearlMultiplier))
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(TideTheme.pearlDeep)
                        }
                    }
                }
            }
        }
    }

    private func handleTap(at location: CGPoint) {
        let burst = game.tapHarvest()
        let f = TideFloater(text: "+\(TideFormat.short(burst)) Brine",
                            x: location.x, y: location.y)
        floaters.append(f)
        if floaters.count > 14 { floaters.removeFirst() }
    }

    private func advanceFloaters() {
        for i in floaters.indices { floaters[i].age += 0.03 }
        floaters.removeAll { $0.age >= 1.0 }
    }
}

struct TideFloater: Identifiable {
    let id = UUID()
    let text: String
    let x: CGFloat
    let y: CGFloat
    var age: Double = 0
}

struct TideBedRow: View {
    let def: BedDef
    let count: Int
    let cost: Double
    let canAfford: Bool
    let perBed: Double      // value-type -> redraws
    let onBuy: () -> Void

    var body: some View {
        TideCard {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(TideTheme.cardAlt)
                        .frame(width: 46, height: 46)
                    bedGlyph
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(def.name)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(TideTheme.textPrimary)
                        if count > 0 {
                            Text("x\(count)")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(TideTheme.accent)
                        }
                    }
                    Text(count > 0 ? "+\(TideFormat.short(perBed))/s each" : def.blurb)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Button(action: onBuy) {
                    VStack(spacing: 1) {
                        Text(TideFormat.short(cost))
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                        Text("Brine")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(canAfford ? TideTheme.textOnAccent : TideTheme.textSecondary)
                    .frame(width: 74, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(canAfford ? TideTheme.accent : TideTheme.disabled)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(!canAfford)
            }
        }
    }

    @ViewBuilder private var bedGlyph: some View {
        switch def.id % 4 {
        case 0: TideWaveIcon(size: 26, color: Color(red: 0.18, green: 0.50, blue: 0.32))
        case 1: TideShellIcon(size: 26, color: Color(red: 0.62, green: 0.55, blue: 0.46))
        case 2: TideShellIcon(size: 26, color: TideTheme.coral)
        default: TidePearlIcon(size: 26)
        }
    }
}
