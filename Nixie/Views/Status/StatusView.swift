import SwiftUI

struct StatusView: View {
    @State private var vm = StatusViewModel()
    @Environment(\.colorScheme) var scheme

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Last refreshed
                if let refreshed = vm.lastRefreshed {
                    HStack {
                        Spacer()
                        Text("Updated \(refreshed, style: .relative) ago")
                            .font(NixieFont.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                // ZeroClaw card
                zeroClawCard

                // Ollama card
                ollamaCard

                // Home Assistant card
                homeAssistantCard

                // System resources card
                systemCard

                // Network card
                networkCard
            }
            .padding(NixieLayout.screenPadding)
            .padding(.bottom, 100)
        }
        .background(scheme == .dark ? Color.darkBackground : Color.lightBackground)
        .overlay {
            if vm.isLoading && vm.status.zeroclaw == nil {
                LoadingView()
            }
        }
        .task {
            vm.startAutoRefresh()
        }
        .onDisappear {
            vm.stopAutoRefresh()
        }
        .refreshable { await vm.refresh() }
    }

    // MARK: - ZeroClaw Card

    private var zeroClawCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            cardHeader(title: "ZeroClaw", icon: "bolt.fill")
            if let zc = vm.status.zeroclaw {
                HStack {
                    statusPill(zc.status == "ok" ? "Operational" : zc.status,
                               color: zc.status == "ok" ? .statusOnline : .statusOffline)
                    Spacer()
                    if let uptime = zc.uptime {
                        Text(uptimeString(uptime))
                            .font(NixieFont.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                if let models = zc.models, !models.isEmpty {
                    Text("Models: " + models.joined(separator: ", "))
                        .font(NixieFont.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                unavailableRow
            }
        }
        .glassCard()
    }

    // MARK: - Ollama Card

    private var ollamaCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            cardHeader(title: "Ollama", icon: "cpu.fill")
            if let ollama = vm.status.ollama {
                if let model = ollama.loadedModel {
                    HStack {
                        Image(systemName: "brain")
                            .foregroundStyle(.nixieAccent)
                        Text(model)
                            .font(NixieFont.caption.bold())
                        Spacer()
                    }
                }
                if let used = ollama.vramUsed, let total = ollama.vramTotal, total > 0 {
                    vramBar(used: used, total: total)
                }
                if let speed = ollama.inferenceSpeed {
                    Text(String(format: "%.1f tok/s", speed))
                        .font(NixieFont.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                unavailableRow
            }
        }
        .glassCard()
    }

    // MARK: - Home Assistant Card

    private var homeAssistantCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            cardHeader(title: "Home Assistant", icon: "house.fill")
            if let ha = vm.status.homeAssistant {
                HStack {
                    statusPill(ha.connected ? "Connected" : "Disconnected",
                               color: ha.connected ? .statusOnline : .statusOffline)
                    Spacer()
                    if let v = ha.version {
                        Text("v\(v)")
                            .font(NixieFont.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                HStack(spacing: 20) {
                    if let entities = ha.entityCount {
                        metricItem(label: "Entities", value: "\(entities)")
                    }
                    if let autos = ha.automationsActive {
                        metricItem(label: "Automations", value: "\(autos)")
                    }
                }
            } else {
                unavailableRow
            }
        }
        .glassCard()
    }

    // MARK: - System Card

    private var systemCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            cardHeader(title: "System", icon: "desktopcomputer")
            if let sys = vm.status.system {
                HStack(spacing: 20) {
                    if let cpu = sys.cpuPercent {
                        circularMetric(label: "CPU", value: cpu)
                    }
                    if let ram = sys.ramPercent {
                        circularMetric(label: "RAM", value: ram)
                    }
                    if let gpu = sys.gpuPercent {
                        circularMetric(label: "GPU", value: gpu)
                    }
                    if let disk = sys.diskPercent {
                        circularMetric(label: "Disk", value: disk)
                    }
                    Spacer()
                }
            } else {
                unavailableRow
            }
        }
        .glassCard()
    }

    // MARK: - Network Card

    private var networkCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            cardHeader(title: "Network", icon: "network")
            HStack {
                Image(systemName: "shield.fill")
                    .foregroundStyle(.nixieAccent)
                Text("Tailscale VPN")
                    .font(NixieFont.caption)
                Spacer()
                if let ms = vm.status.latencyMs {
                    Text(String(format: "%.0fms", ms))
                        .font(NixieFont.monoSmall)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .glassCard()
    }

    // MARK: - Helpers

    private func cardHeader(title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.nixieAccent)
            Text(title)
                .font(NixieFont.body.bold())
        }
    }

    private var unavailableRow: some View {
        Text("Unavailable, sir.")
            .font(NixieFont.caption)
            .foregroundStyle(.tertiary)
    }

    private func statusPill(_ label: String, color: Color) -> some View {
        Text(label)
            .font(NixieFont.caption.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15), in: Capsule())
    }

    private func metricItem(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(NixieFont.body.bold())
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }

    private func circularMetric(label: String, value: Double) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: CGFloat(value / 100))
                    .stroke(resourceColor(value), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(value))%")
                    .font(.system(size: 9, weight: .bold))
            }
            .frame(width: 48, height: 48)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }

    private func vramBar(used: Int, total: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondary.opacity(0.2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(resourceColor(Double(used) / Double(total) * 100))
                        .frame(width: geo.size.width * CGFloat(used) / CGFloat(total))
                }
            }
            .frame(height: 8)
            Text("\(used)MB / \(total)MB VRAM")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }

    private func resourceColor(_ pct: Double) -> Color {
        if pct < 60 { return .statusOnline }
        if pct < 85 { return .statusSlow }
        return .statusOffline
    }

    private func uptimeString(_ seconds: Double) -> String {
        let s = Int(seconds)
        if s < 3600 { return "\(s / 60)m uptime" }
        if s < 86400 { return "\(s / 3600)h uptime" }
        return "\(s / 86400)d uptime"
    }
}
