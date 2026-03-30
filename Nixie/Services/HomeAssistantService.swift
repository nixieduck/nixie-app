import Foundation
import Observation

// Routes Home Assistant commands through ZeroClaw MCP tools.

@Observable
final class HomeAssistantService {
    static let shared = HomeAssistantService()

    var rooms: [HARoom] = []
    var isLoading: Bool = false
    var lastError: String? = nil

    private let zeroclaw = ZeroClawService.shared

    private init() {}

    // MARK: - Load Rooms/Devices

    func loadRooms() async {
        await MainActor.run { isLoading = true }

        let prompt = """
        List all Home Assistant areas/rooms and their entities in JSON format. \
        Return a JSON array of objects with fields: id, name, devices (array of: id, name, type, state, attributes). \
        Types: light, switch, sensor, climate, fan, lock. \
        Only output raw JSON, no explanation.
        """

        let messages = [ChatMessage(role: .user, content: prompt)]

        do {
            let response = try await zeroclaw.chat(messages: messages, model: "nixie")
            if let data = extractJSON(from: response),
               let decoded = try? JSONDecoder().decode([HARoom].self, from: data) {
                await MainActor.run {
                    rooms = decoded
                    isLoading = false
                }
            } else {
                await MainActor.run {
                    isLoading = false
                    lastError = "Could not parse room data, sir."
                }
            }
        } catch {
            await MainActor.run {
                isLoading = false
                lastError = error.localizedDescription
            }
        }
    }

    // MARK: - Toggle Device

    func toggleDevice(_ device: HADevice) async {
        let action = device.state == "on" ? "turn_off" : "turn_on"
        let messages = [
            ChatMessage(role: .user,
                        content: "Use Home Assistant to call \(action) on entity \(device.id). Confirm only.")
        ]
        _ = try? await zeroclaw.chat(messages: messages)
        HapticManager.impact(.light)
    }

    // MARK: - Set Brightness

    func setBrightness(_ device: HADevice, brightness: Int) async {
        let pct = Int((Double(brightness) / 255.0) * 100)
        let messages = [
            ChatMessage(role: .user,
                        content: "Use Home Assistant to set brightness of \(device.id) to \(pct)%. Confirm only.")
        ]
        _ = try? await zeroclaw.chat(messages: messages)
    }

    // MARK: - Helpers

    private func extractJSON(from text: String) -> Data? {
        // Pull out a JSON array from the response
        if let start = text.range(of: "["),
           let end = text.range(of: "]", options: .backwards) {
            let json = String(text[start.lowerBound...end.upperBound])
            return json.data(using: .utf8)
        }
        return text.data(using: .utf8)
    }
}
