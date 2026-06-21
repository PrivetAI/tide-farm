import SwiftUI

struct TideContentView: View {
    @EnvironmentObject var game: TideGameModel
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TideTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case 0:
                        NavigationView { TideShoreView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    case 1:
                        NavigationView { TideMarketView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    case 2:
                        NavigationView { TideAlmanacView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    default:
                        NavigationView { TideSettingsView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }

            if let summary = game.offlineSummary {
                TideOfflineOverlay(summary: summary) {
                    game.dismissOfflineSummary()
                }
            }
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "Shore", AnyView(TideWaveIcon(size: 24, color: tabColor(0))))
            tabButton(1, "Market", AnyView(TideBagIcon(size: 24, color: tabColor(1))))
            tabButton(2, "Almanac", AnyView(TideBookIcon(size: 24, color: tabColor(2))))
            tabButton(3, "Settings", AnyView(TideGearIcon(size: 24, color: tabColor(3))))
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(
            TideTheme.card
                .shadow(color: TideTheme.shadow, radius: 6, y: -2)
                .edgesIgnoringSafeArea(.bottom)
        )
    }

    private func tabColor(_ i: Int) -> Color {
        selectedTab == i ? TideTheme.accent : TideTheme.textSecondary.opacity(0.5)
    }

    private func tabButton(_ index: Int, _ label: String, _ icon: AnyView) -> some View {
        Button {
            selectedTab = index
        } label: {
            VStack(spacing: 4) {
                icon.frame(height: 26)
                Text(label)
                    .font(.system(size: 11, weight: selectedTab == index ? .bold : .medium, design: .rounded))
                    .foregroundColor(tabColor(index))
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Reusable card
struct TideCard<Content: View>: View {
    var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(TideTheme.card)
                    .shadow(color: TideTheme.shadow, radius: 6, y: 2)
            )
    }
}

// Offline earnings overlay
struct TideOfflineOverlay: View {
    let summary: TideOfflineSummary
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
                .onTapGesture { onDismiss() }
            VStack(spacing: 16) {
                TideDropIcon(size: 56)
                Text("While You Were Away")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(TideTheme.textPrimary)
                Text("The tide kept turning for \(summary.durationText).")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(TideTheme.textSecondary)
                    .multilineTextAlignment(.center)
                HStack(spacing: 6) {
                    Text("+\(TideFormat.short(summary.brine))")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(TideTheme.brine)
                    Text("Brine")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(TideTheme.textSecondary)
                }
                Button(action: onDismiss) {
                    Text("Collect")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(TideTheme.textOnAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14).fill(TideTheme.accent))
                }
            }
            .padding(22)
            .background(RoundedRectangle(cornerRadius: 24).fill(TideTheme.card))
            .padding(.horizontal, 40)
        }
    }
}
