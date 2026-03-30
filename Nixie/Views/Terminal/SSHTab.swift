import SwiftUI

// SwiftTerm integration for SSH terminal emulation.
// When SwiftTerm SPM package is added, uncomment the full implementation below.

struct SSHTab: View {
    @Environment(SSHService.self) var sshService

    var body: some View {
        Group {
            switch sshService.state {
            case .disconnected:
                disconnectedView
            case .connecting:
                connectingView
            case .connected:
                connectedView
            case .error(let msg):
                errorView(msg)
            }
        }
        .background(Color(hex: "#0D0D0D"))
    }

    // MARK: - States

    private var disconnectedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "terminal.fill")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("SSH Terminal")
                .font(NixieFont.body.bold())
                .foregroundStyle(.primary)

            if sshService.host.isEmpty {
                Text("Configure SSH credentials in Settings, sir.")
                    .font(NixieFont.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 4) {
                    Text("\(sshService.username)@\(sshService.host):\(sshService.port)")
                        .font(NixieFont.monoSmall)
                        .foregroundStyle(Color.nixieAccent)
                    Button {
                        Task { await sshService.connect() }
                        HapticManager.impact(.medium)
                    } label: {
                        Text("Connect")
                            .font(NixieFont.body.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 10)
                            .background(Color.nixieAccent, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var connectingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(.nixieAccent)
                .scaleEffect(1.5)
            Text("Establishing connection, sir...")
                .font(NixieFont.monoSmall)
                .foregroundStyle(Color.nixieAccent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var connectedView: some View {
        // SwiftTerm TerminalView would be embedded here.
        // Add SwiftTerm via SPM: https://github.com/migueldeicaza/SwiftTerm
        //
        // import SwiftTerm
        //
        // struct SwiftTermView: UIViewRepresentable {
        //     func makeUIView(context: Context) -> TerminalView {
        //         let tv = TerminalView(frame: .zero)
        //         // configure connection
        //         return tv
        //     }
        //     func updateUIView(_ uiView: TerminalView, context: Context) {}
        // }
        //
        // return SwiftTermView()
        //     .ignoresSafeArea()

        VStack(spacing: 16) {
            HStack {
                Circle().fill(Color.statusOnline).frame(width: 8, height: 8)
                Text("Connected to \(sshService.host)")
                    .font(NixieFont.monoSmall)
                    .foregroundStyle(Color.statusOnline)
                Spacer()
                Button {
                    sshService.disconnect()
                    HapticManager.impact(.medium)
                } label: {
                    Text("Disconnect")
                        .font(NixieFont.monoSmall)
                        .foregroundStyle(.statusOffline)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(hex: "#1A1A1A"))

            Text("Add SwiftTerm via SPM to enable full terminal emulation, sir.\n\nhttps://github.com/migueldeicaza/SwiftTerm")
                .font(NixieFont.monoSmall)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()

            Spacer()
        }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.statusOffline)
            Text("Connection failed, sir.")
                .font(NixieFont.body.bold())
                .foregroundStyle(.primary)
            Text(message)
                .font(NixieFont.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                Task { await sshService.connect() }
            } label: {
                Text("Retry")
                    .font(NixieFont.body.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 10)
                    .background(Color.nixieAccent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
