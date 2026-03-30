import SwiftUI

struct ConnectionIndicator: View {
    var state: ConnectionState
    var showLabel: Bool = false
    @State private var isPulsing = false

    private var color: Color {
        switch state {
        case .connected:    return .statusOnline
        case .slow:         return .statusSlow
        case .disconnected: return .statusOffline
        case .unknown:      return Color(hex: "#8A8A8A")
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                // Pulse ring (only when connected or slow)
                if state == .connected || state == .slow {
                    Circle()
                        .fill(color.opacity(0.3))
                        .frame(width: 14, height: 14)
                        .scaleEffect(isPulsing ? 1.6 : 1.0)
                        .opacity(isPulsing ? 0 : 0.6)
                        .animation(.easeOut(duration: 1.5).repeatForever(autoreverses: false),
                                   value: isPulsing)
                }
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
            }
            if showLabel {
                Text(state.label)
                    .font(NixieFont.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { isPulsing = true }
    }
}

#Preview {
    VStack(spacing: 16) {
        ConnectionIndicator(state: .connected,    showLabel: true)
        ConnectionIndicator(state: .slow,         showLabel: true)
        ConnectionIndicator(state: .disconnected, showLabel: true)
        ConnectionIndicator(state: .unknown,      showLabel: true)
    }
    .padding()
}
