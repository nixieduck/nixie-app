import SwiftUI

struct DashboardView: View {
    @State private var vm = DashboardViewModel()
    @Environment(ZeroClawService.self) var zeroclaw
    @Environment(ConnectionMonitor.self) var monitor
    @Environment(\.colorScheme) var scheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Greeting
                Text(vm.greeting)
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                    .padding(.top, 8)

                // Connection status card
                connectionCard

                // Quick actions
                quickActionsSection

                // Recent conversations
                recentChatsCard

                // Home status (if available)
                homeStatusCard

                // System health mini-card
                systemHealthCard
            }
            .padding(NixieLayout.screenPadding)
            .padding(.bottom, 100) // room for floating orb
        }
        .background(scheme == .dark ? Color.darkBackground : Color.lightBackground)
        .task { await vm.load() }
        .refreshable { await vm.load() }
    }

    // MARK: - Connection Card

    private var connectionCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("ZeroClaw")
                    .font(NixieFont.body.bold())
                HStack(spacing: 8) {
                    ConnectionIndicator(state: monitor.state, showLabel: true)
                    if let ms = monitor.latencyMs {
                        Text(String(format: "%.0fms", ms))
                            .font(NixieFont.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
            Image(systemName: "server.rack")
                .font(.title2)
                .foregroundStyle(.tertiary)
        }
        .glassCard()
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick Actions")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(vm.quickActions) { action in
                        quickActionChip(action)
                    }
                }
            }
        }
    }

    private func quickActionChip(_ action: QuickAction) -> some View {
        Button {
            HapticManager.impact(.light)
            // TODO: hook into ChatViewModel to send command
        } label: {
            HStack(spacing: 8) {
                Image(systemName: action.icon)
                    .font(.caption.bold())
                    .foregroundStyle(.nixieAccent)
                Text(action.label)
                    .font(NixieFont.caption.bold())
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .glassCard(padding: 0)
            .padding(1)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Recent Chats Card

    private var recentChatsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Recent")
            if vm.recentConversations.isEmpty {
                Text("Standing by, sir. What can I assist with?")
                    .font(NixieFont.caption)
                    .foregroundStyle(.secondary)
                    .glassCard()
            } else {
                ForEach(vm.recentConversations.prefix(3)) { convo in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(convo.title)
                            .font(NixieFont.body.bold())
                        Text(convo.preview)
                            .font(NixieFont.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    .glassCard()
                }
            }
        }
    }

    // MARK: - Home Status Card

    private var homeStatusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Home")
            if let ha = vm.serverStatus.homeAssistant {
                HStack(spacing: 16) {
                    statusBadge(
                        icon: "house.fill",
                        label: "HA",
                        value: ha.connected ? "Online" : "Offline",
                        valueColor: ha.connected ? .statusOnline : .statusOffline
                    )
                    if let count = ha.entityCount {
                        statusBadge(icon: "square.grid.2x2", label: "Entities", value: "\(count)")
                    }
                    if let autos = ha.automationsActive {
                        statusBadge(icon: "bolt.fill", label: "Active", value: "\(autos)")
                    }
                    Spacer()
                }
                .glassCard()
            } else {
                Text("Home controls are unavailable right now, sir.")
                    .font(NixieFont.caption)
                    .foregroundStyle(.secondary)
                    .glassCard()
            }
        }
    }

    // MARK: - System Health Card

    private var systemHealthCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "System")
            if let sys = vm.serverStatus.system {
                HStack(spacing: 16) {
                    if let cpu = sys.cpuPercent {
                        gaugeView(label: "CPU", value: cpu)
                    }
                    if let ram = sys.ramPercent {
                        gaugeView(label: "RAM", value: ram)
                    }
                    if let gpu = sys.gpuPercent {
                        gaugeView(label: "GPU", value: gpu)
                    }
                    Spacer()
                }
                .glassCard()
            } else if vm.isLoadingStatus {
                LoadingView(message: "One moment, sir...")
                    .frame(height: 60)
                    .glassCard()
            } else {
                Text("System metrics unavailable, sir.")
                    .font(NixieFont.caption)
                    .foregroundStyle(.secondary)
                    .glassCard()
            }
        }
    }

    // MARK: - Helpers

    private func statusBadge(icon: String, label: String, value: String, valueColor: Color = .primary) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(NixieFont.caption.bold())
                .foregroundStyle(valueColor)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
    }

    private func gaugeView(label: String, value: Double) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 3)
                Circle()
                    .trim(from: 0, to: value / 100)
                    .stroke(gaugeColor(value), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(value))%")
                    .font(.system(size: 9, weight: .bold))
            }
            .frame(width: 40, height: 40)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }

    private func gaugeColor(_ value: Double) -> Color {
        if value < 60 { return .statusOnline }
        if value < 85 { return .statusSlow }
        return .statusOffline
    }
}
