import Foundation
import Observation

@Observable
final class StatusViewModel {
    var status: ServerStatus = ServerStatus()
    var isLoading: Bool = false
    var lastRefreshed: Date? = nil

    private let zeroclaw = ZeroClawService.shared
    private var refreshTask: Task<Void, Never>? = nil

    func startAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = Task {
            while !Task.isCancelled {
                await refresh()
                try? await Task.sleep(for: .seconds(30))
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
    }

    func refresh() async {
        await MainActor.run { isLoading = true }
        await zeroclaw.checkHealth()

        // Request detailed status from ZeroClaw
        let messages = [ChatMessage(role: .user, content: """
            Provide system status in this exact JSON format (fill in real values):
            {
              "zeroclaw": {"status": "ok", "uptime": 12345},
              "ollama": {"loaded_model": "nixie", "vram_used": 4096, "vram_total": 8192},
              "home_assistant": {"connected": true, "entity_count": 42, "automations_active": 8},
              "system": {"cpu_percent": 12.5, "ram_percent": 45.0, "gpu_percent": 30.0, "disk_percent": 60.0}
            }
            Output only the JSON.
            """)]

        do {
            let response = try await zeroclaw.chat(messages: messages, model: "nixie")
            if let data = extractJSON(from: response) {
                struct FullStatus: Decodable {
                    var zeroclaw: ZeroClawHealth?
                    var ollama: OllamaStatus?
                    var homeAssistant: HomeAssistantStatus?
                    var system: SystemResources?

                    enum CodingKeys: String, CodingKey {
                        case zeroclaw, ollama, system
                        case homeAssistant = "home_assistant"
                    }
                }
                let decoded = try JSONDecoder().decode(FullStatus.self, from: data)
                await MainActor.run {
                    status.zeroclaw = decoded.zeroclaw
                    status.ollama = decoded.ollama
                    status.homeAssistant = decoded.homeAssistant
                    status.system = decoded.system
                    status.lastUpdated = Date()
                    lastRefreshed = Date()
                    isLoading = false
                }
            }
        } catch {
            await MainActor.run {
                status.lastUpdated = lastRefreshed
                isLoading = false
            }
        }
    }

    private func extractJSON(from text: String) -> Data? {
        if let start = text.range(of: "{"),
           let end = text.range(of: "}", options: .backwards) {
            let json = String(text[start.lowerBound...end.upperBound])
            return json.data(using: .utf8)
        }
        return nil
    }
}
