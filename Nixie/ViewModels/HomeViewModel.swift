import Foundation
import Observation

@Observable
final class HomeViewModel {
    var rooms: [HARoom] = []
    var isLoading: Bool = false
    var errorMessage: String? = nil

    private let haService = HomeAssistantService.shared

    func load() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        await haService.loadRooms()
        await MainActor.run {
            rooms = haService.rooms
            isLoading = false
            if rooms.isEmpty && haService.lastError != nil {
                errorMessage = haService.lastError
            }
        }
    }

    func toggleDevice(_ device: HADevice) async {
        await haService.toggleDevice(device)
        // Optimistic update
        if let roomIdx = rooms.firstIndex(where: { $0.devices.contains(where: { $0.id == device.id }) }),
           let devIdx  = rooms[roomIdx].devices.firstIndex(where: { $0.id == device.id }) {
            rooms[roomIdx].devices[devIdx].state = device.state == "on" ? "off" : "on"
        }
    }

    func setBrightness(_ device: HADevice, brightness: Int) async {
        await haService.setBrightness(device, brightness: brightness)
        if let roomIdx = rooms.firstIndex(where: { $0.devices.contains(where: { $0.id == device.id }) }),
           let devIdx  = rooms[roomIdx].devices.firstIndex(where: { $0.id == device.id }) {
            rooms[roomIdx].devices[devIdx].attributes?.brightness = brightness
        }
    }
}
