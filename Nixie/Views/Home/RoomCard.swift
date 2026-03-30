import SwiftUI

struct RoomCard: View {
    let room: HARoom
    var onToggle: (HADevice) async -> Void
    var onBrightness: (HADevice, Int) async -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Room header
            Text(room.name)
                .font(NixieFont.body.bold())
                .foregroundStyle(.primary)

            NixieDivider()

            // Devices
            ForEach(room.devices) { device in
                deviceRow(device)
            }
        }
        .glassCard()
    }

    @ViewBuilder
    private func deviceRow(_ device: HADevice) -> some View {
        switch device.type {
        case .light:
            lightRow(device)
        case .switchDev:
            toggleRow(device, icon: "poweroutlet.type.b.fill")
        case .fan:
            toggleRow(device, icon: "fan.fill")
        case .lock:
            lockRow(device)
        case .sensor, .climate:
            sensorRow(device)
        case .unknown:
            EmptyView()
        }
    }

    // MARK: - Light Row

    private func lightRow(_ device: HADevice) -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: device.state == "on" ? "lightbulb.fill" : "lightbulb")
                    .foregroundStyle(device.state == "on" ? .nixieAccent : .secondary)
                    .frame(width: 20)
                Text(device.name)
                    .font(NixieFont.body)
                Spacer()
                Toggle("", isOn: .init(
                    get: { device.state == "on" },
                    set: { _ in Task { await onToggle(device) } }
                ))
                .tint(.nixieAccent)
                .labelsHidden()
            }

            // Brightness slider for dimmable lights
            if device.state == "on",
               let brightness = device.attributes?.brightness {
                HStack {
                    Image(systemName: "sun.min")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Slider(
                        value: .init(
                            get: { Double(brightness) },
                            set: { val in Task { await onBrightness(device, Int(val)) } }
                        ),
                        in: 0...255
                    )
                    .tint(.nixieAccent)
                    Image(systemName: "sun.max")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.leading, 24)
            }
        }
    }

    // MARK: - Generic Toggle Row

    private func toggleRow(_ device: HADevice, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(device.state == "on" ? .nixieAccent : .secondary)
                .frame(width: 20)
            Text(device.name)
                .font(NixieFont.body)
            Spacer()
            Toggle("", isOn: .init(
                get: { device.state == "on" },
                set: { _ in Task { await onToggle(device) } }
            ))
            .tint(.nixieAccent)
            .labelsHidden()
        }
    }

    // MARK: - Lock Row

    private func lockRow(_ device: HADevice) -> some View {
        HStack {
            Image(systemName: device.state == "locked" ? "lock.fill" : "lock.open.fill")
                .foregroundStyle(device.state == "locked" ? .statusOnline : .statusOffline)
                .frame(width: 20)
            Text(device.name)
                .font(NixieFont.body)
            Spacer()
            Button {
                Task { await onToggle(device) }
                HapticManager.notification(.warning)
            } label: {
                Text(device.state == "locked" ? "Unlock" : "Lock")
                    .font(NixieFont.caption.bold())
                    .foregroundStyle(.nixieAccent)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Sensor Row

    private func sensorRow(_ device: HADevice) -> some View {
        HStack {
            Image(systemName: "thermometer.medium")
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(device.name)
                .font(NixieFont.body)
            Spacer()
            Text(device.state)
                .font(NixieFont.caption)
                .foregroundStyle(.secondary)
        }
    }
}
