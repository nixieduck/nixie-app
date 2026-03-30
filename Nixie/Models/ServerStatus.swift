import Foundation

// MARK: - ZeroClaw Health Response

struct ZeroClawHealth: Codable {
    var status: String
    var uptime: Double?
    var models: [String]?
    var mcpTools: [String]?

    enum CodingKeys: String, CodingKey {
        case status
        case uptime
        case models
        case mcpTools = "mcp_tools"
    }
}

// MARK: - Ollama Status

struct OllamaStatus: Codable {
    var loadedModel: String?
    var vramUsed: Int?
    var vramTotal: Int?
    var inferenceSpeed: Double?

    enum CodingKeys: String, CodingKey {
        case loadedModel  = "loaded_model"
        case vramUsed     = "vram_used"
        case vramTotal    = "vram_total"
        case inferenceSpeed = "inference_speed"
    }
}

// MARK: - Home Assistant Status

struct HomeAssistantStatus: Codable {
    var connected: Bool
    var entityCount: Int?
    var automationsActive: Int?
    var version: String?

    enum CodingKeys: String, CodingKey {
        case connected
        case entityCount      = "entity_count"
        case automationsActive = "automations_active"
        case version
    }
}

// MARK: - System Resources

struct SystemResources: Codable {
    var cpuPercent: Double?
    var ramPercent: Double?
    var gpuPercent: Double?
    var diskPercent: Double?

    enum CodingKeys: String, CodingKey {
        case cpuPercent  = "cpu_percent"
        case ramPercent  = "ram_percent"
        case gpuPercent  = "gpu_percent"
        case diskPercent = "disk_percent"
    }
}

// MARK: - Aggregate Server Status

struct ServerStatus {
    var zeroclaw: ZeroClawHealth?
    var ollama: OllamaStatus?
    var homeAssistant: HomeAssistantStatus?
    var system: SystemResources?
    var latencyMs: Double?
    var lastUpdated: Date?
}

// MARK: - Connection State

enum ConnectionState: Equatable {
    case unknown
    case connected
    case slow
    case disconnected

    var color: String {
        switch self {
        case .connected:    return "#34C759"
        case .slow:         return "#FF9500"
        case .disconnected: return "#FF3B30"
        case .unknown:      return "#8A8A8A"
        }
    }

    var label: String {
        switch self {
        case .connected:    return "Connected"
        case .slow:         return "Slow"
        case .disconnected: return "Disconnected"
        case .unknown:      return "Unknown"
        }
    }
}

// MARK: - Models List Response

struct ModelsResponse: Codable {
    var data: [ModelInfo]

    struct ModelInfo: Codable, Identifiable {
        var id: String
        var object: String?
        var created: Int?
        var ownedBy: String?

        enum CodingKeys: String, CodingKey {
            case id, object, created
            case ownedBy = "owned_by"
        }
    }
}
