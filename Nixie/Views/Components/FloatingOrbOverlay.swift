import SwiftUI

// Global overlay that renders the minimized orb on non-Chat pages.
// Tap navigates to Chat.

struct FloatingOrbOverlay: View {
    @Binding var currentPage: NavPage
    @Environment(WakeWordService.self) var wakeWord

    @AppStorage("miniOrbHidden") private var miniOrbHidden = false

    var body: some View {
        if currentPage != .chat && !miniOrbHidden {
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    orbButton
                        .padding(NixieLayout.orbMargin)
                }
            }
        }
    }

    private var orbButton: some View {
        Button {
            HapticManager.impact(.light)
            withAnimation(.spring(duration: 0.4)) {
                currentPage = .chat
            }
        } label: {
            ZStack {
                // Warm background glow behind orb
                OrbGlowBackground(intensity: 0.2)
                    .frame(width: NixieLayout.orbMiniSize * 2,
                           height: NixieLayout.orbMiniSize * 2)

                NixieOrb(
                    state: wakeWord.orbState,
                    size: NixieLayout.orbMiniSize,
                    micLevel: wakeWord.micLevel
                )
            }
        }
        .buttonStyle(.plain)
    }
}
