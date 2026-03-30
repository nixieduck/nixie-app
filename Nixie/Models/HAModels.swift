import Foundation

// MARK: - Home Assistant Room & Device Models

struct HARoom: Identifiable, Codable {
    var id: String
    var name: String
    var devices: [HADevice]
}

struct HADevice: Identifiable, Codable {
    var id: String          // entity_id
    var name: String
    var type: HADeviceType
    var state: String       // "on", "off", or numeric string
    var attributes: HADeviceAttributes?
}

enum HADeviceType: String, Codable {
    case light     = "light"
    case switchDev = "switch"
    case sensor    = "sensor"
    case climate   = "climate"
    case fan       = "fan"
    case lock      = "lock"
    case unknown   = "unknown"
}

struct HADeviceAttributes: Codable {
    var brightness: Int?        // 0-255
    var colorTemp: Int?
    var minMireds: Int?
    var maxMireds: Int?
    var temperature: Double?    // thermostat setpoint
    var currentTemperature: Double?
    var humidity: Double?
    var friendlyName: String?

    enum CodingKeys: String, CodingKey {
        case brightness
        case colorTemp         = "color_temp"
        case minMireds         = "min_mireds"
        case maxMireds         = "max_mireds"
        case temperature
        case currentTemperature = "current_temperature"
        case humidity
        case friendlyName      = "friendly_name"
    }
}
