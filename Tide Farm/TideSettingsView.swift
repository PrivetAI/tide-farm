import SwiftUI

// Tab 3 — about, progress reset, and Privacy Policy (WebView sheet, no gate check).
struct TideSettingsView: View {
    @EnvironmentObject var game: TideGameModel
    @State private var showPrivacy = false
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                TideCard {
                    VStack(spacing: 10) {
                        TideDropIcon(size: 56)
                        Text("Tide Farm")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(TideTheme.textPrimary)
                        Text("Tend a coast where the sea sets the rhythm of the harvest.")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(TideTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }

                Button(action: { showPrivacy = true }) {
                    settingsRow("Privacy Policy", color: TideTheme.accent)
                }
                .buttonStyle(PlainButtonStyle())

                Button(action: { showResetConfirm = true }) {
                    settingsRow("Reset All Progress", color: TideTheme.coral)
                }
                .buttonStyle(PlainButtonStyle())

                Text("Version 1.0")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(TideTheme.textSecondary)
                    .padding(.top, 6)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(TideTheme.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(isPresented: $showPrivacy) {
            TideFarmWebPanel(urlString: "https://compostidle.org/click.php")
                .edgesIgnoringSafeArea(.bottom)
                .background(Color.black.ignoresSafeArea())
        }
        .alert(isPresented: $showResetConfirm) {
            Alert(
                title: Text("Reset all progress?"),
                message: Text("This permanently clears your Brine, beds, upgrades and Pearls."),
                primaryButton: .destructive(Text("Reset")) { game.fullReset() },
                secondaryButton: .cancel()
            )
        }
    }

    private func settingsRow(_ title: String, color: Color) -> some View {
        TideCard {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(color)
                Spacer()
                TideChevron(size: 16)
            }
        }
    }
}
