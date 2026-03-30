import Foundation
import Observation
import SwiftData

struct QuickAction: Identifiable {
    let id = UUID()
    let label: String
    let icon: String
    let command: String
}

@Observable
final class DashboardViewModel {
    var greeting: String = ""
    var serverStatus: ServerStatus = ServerStatus()
    var recentConversations: [Conversation] = []
    var isLoadingStatus: Bool = false

    private let zeroclaw = ZeroClawService.shared
    private let haService = HomeAssistantService.shared

    let quickActions: [QuickAction] = [
        QuickAction(label: "Lights",  icon: "lightbulb.fill",    command: "Turn on all lights"),
        QuickAction(label: "Music",   icon: "music.note",         command: "Play some music"),
        QuickAction(label: "Weather", icon: "cloud.sun.fill",     command: "What's the weather?"),
        QuickAction(label: "Lock up", icon: "lock.fill",          command: "Lock all doors"),
        QuickAction(label: "Dim",     icon: "moon.fill",          command: "Dim the lights to 30%"),
        QuickAction(label: "Status",  icon: "chart.bar.fill",     command: "What's the system status?")
    ]

    // MARK: - Load

    func load() async {
        updateGreeting()
        await fetchStatus()
    }

    func updateGreeting() {
        let hour = Calendar.current.component(.hour, from: Date())
        let greeting: String
        switch hour {
        case 0..<12:  greeting = "Good morning, sir."
        case 12..<17: greeting = "Good afternoon, sir."
        default:      greeting = "Good evening, sir."
        }
        self.greeting = greeting
    }

    func fetchStatus() async {
        await MainActor.run { isLoadingStatus = true }
        await zeroclaw.checkHealth()

        // Attempt to get system resource info from ZeroClaw
        let statusMessages = [ChatMessage(role: .user,
            content: "Report system health briefly: ZeroClaw uptime, Ollama model loaded, CPU/RAM percentages. JSON format: {zeroclaw:{status,uptime},system:{cpu_percent,ram_percent}}.")]
        if let response = try? await zeroclaw.chat(messages: statusMessages, model: "nixie"),
           let data = response.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            // Parse loosely
            var status = ServerStatus()
            if let zc = json["zeroclaw"] as? [String: Any] {
                status.zeroclaw = ZeroClawHealth(
                    status: zc["status"] as? String ?? "ok",
                    uptime: zc["uptime"] as? Double
                )
            }
            if let sys = json["system"] as? [String: Any] {
                status.system = SystemResources(
                    cpuPercent: sys["cpu_percent"] as? Double,
                    ramPercent: sys["ram_percent"] as? Double
                )
            }
            status.lastUpdated = Date()
            await MainActor.run { serverStatus = status }
        }

        await MainActor.run { isLoadingStatus = false }
    }
}
