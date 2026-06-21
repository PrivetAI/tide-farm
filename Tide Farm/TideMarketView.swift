import SwiftUI

// Tab 1 — buy upgrades and perform the Seasonal Migration (prestige).
struct TideMarketView: View {
    @EnvironmentObject var game: TideGameModel
    @State private var showMigrateConfirm = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                migrationCard
                header("Upgrades", "One-time improvements to your beds and tides.")
                ForEach(availableUpgrades) { up in
                    upgradeRow(up)
                }
                if availableUpgrades.isEmpty {
                    Text("Every upgrade purchased. The coast is yours.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                        .padding(.vertical, 20)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(TideTheme.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    // Show purchased upgrades hidden; list the rest in catalog order.
    private var availableUpgrades: [UpgradeDef] {
        UpgradeDef.all.filter { !game.purchasedUpgrades.contains($0.id) }
    }

    private func header(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(TideTheme.textPrimary)
            Text(subtitle)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(TideTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func upgradeRow(_ up: UpgradeDef) -> some View {
        let canAfford = game.brine >= up.cost
        return TideCard {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(TideTheme.cardAlt).frame(width: 46, height: 46)
                    TideShellIcon(size: 26, color: TideTheme.accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(up.name)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(TideTheme.textPrimary)
                    Text(up.blurb)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
                Button(action: { game.buyUpgrade(up.id) }) {
                    VStack(spacing: 1) {
                        Text(TideFormat.short(up.cost))
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                        Text("Brine")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(canAfford ? TideTheme.textOnAccent : TideTheme.textSecondary)
                    .frame(width: 74, height: 44)
                    .background(RoundedRectangle(cornerRadius: 12).fill(canAfford ? TideTheme.accent : TideTheme.disabled))
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(!canAfford)
            }
        }
    }

    private var migrationCard: some View {
        TideCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    TidePearlIcon(size: 30)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Seasonal Migration")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(TideTheme.textPrimary)
                        Text("Hold \(TideFormat.short(game.pearls)) Pearls • \(TideFormat.multiplier(game.pearlMultiplier)) yield")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(TideTheme.pearlDeep)
                    }
                    Spacer()
                }
                Text("Reset your Brine, beds and upgrades to gather Pearls. Each Pearl permanently raises all yield. Lifetime stats are kept.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(TideTheme.textSecondary)

                if game.totalBrineEarned >= game.prestigeUnlock {
                    let next = game.pearlsFromMigration()
                    let gain = max(0, next - game.pearls)
                    Button(action: { if game.canMigrate { showMigrateConfirm = true } }) {
                        Text(game.canMigrate ? "Migrate for +\(TideFormat.short(gain)) Pearls" : "Grow more before migrating")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(game.canMigrate ? TideTheme.textOnAccent : TideTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(game.canMigrate ? TideTheme.pearlDeep : TideTheme.disabled))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!game.canMigrate)
                } else {
                    let progress = min(1.0, game.totalBrineEarned / game.prestigeUnlock)
                    VStack(spacing: 4) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(TideTheme.cardAlt)
                                Capsule().fill(TideTheme.pearlDeep)
                                    .frame(width: max(0, min(1, progress)) * geo.size.width)
                            }
                        }
                        .frame(height: 8)
                        Text("Unlocks at \(TideFormat.short(game.prestigeUnlock)) lifetime Brine (\(TideFormat.percent(progress)))")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(TideTheme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .alert(isPresented: $showMigrateConfirm) {
            Alert(
                title: Text("Begin Seasonal Migration?"),
                message: Text("Brine, beds and upgrades reset. You keep your Pearls and lifetime records."),
                primaryButton: .destructive(Text("Migrate")) { game.migrate() },
                secondaryButton: .cancel()
            )
        }
    }
}
