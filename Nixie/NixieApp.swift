import SwiftUI
import SwiftData

@main
struct NixieApp: App {
    @State private var zeroClawService   = ZeroClawService.shared
    @State private var wakeWordService   = WakeWordService.shared
    @State private var connectionMonitor = ConnectionMonitor.shared
    @State private var sshService        = SSHService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(zeroClawService)
                .environment(wakeWordService)
                .environment(connectionMonitor)
                .environment(sshService)
                .modelContainer(for: [Conversation.self, Message.self])
                .onAppear {
                    wakeWordService.start()
                    connectionMonitor.start()
                }
        }
    }
}
