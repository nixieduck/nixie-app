import SwiftUI

enum NavPage: String, CaseIterable {
    case dashboard = "dashboard"
    case chat      = "chat"
    case home      = "home"
    case terminal  = "terminal"
    case status    = "status"
    case settings  = "settings"

    var label: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .chat:      return "Chat"
        case .home:      return "Home"
        case .terminal:  return "Terminal"
        case .status:    return "Status"
        case .settings:  return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: return "house.fill"
        case .chat:      return "bubble.left.and.bubble.right.fill"
        case .home:      return "lightbulb.fill"
        case .terminal:  return "terminal.fill"
        case .status:    return "chart.bar.fill"
        case .settings:  return "gearshape.fill"
        }
    }
}

struct SidebarView: View {
    @Binding var currentPage: NavPage
    @Binding var isOpen: Bool
    @Environment(ConnectionMonitor.self) var monitor
    @Environment(\.colorScheme) var scheme

    private let mainPages: [NavPage] = [.dashboard, .chat, .home, .terminal, .status]

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Spacer()
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            header
                .padding(.top, 60)
                .padding(.bottom, 24)
                .padding(.horizontal, 20)

            NixieDivider().padding(.horizontal, 20)

            // Navigation items
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(mainPages, id: \.self) { page in
                        navItem(page)
                    }
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 12)
            }

            Spacer()

            // Settings at bottom
            NixieDivider().padding(.horizontal, 20)
            navItem(.settings)
                .padding(.horizontal, 12)
                .padding(.bottom, 40)
        }
        .frame(width: NixieLayout.sidebarWidth)
        .background(.regularMaterial)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(scheme == .dark ? Color.darkDivider : Color.lightDivider)
                .frame(width: 0.5)
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Nixie wordmark
            HStack(spacing: 10) {
                NixieOrb(state: .idle, size: 32)
                Text("NIXIE")
                    .font(.title3.bold())
                    .tracking(3)
                    .foregroundStyle(.primary)
            }

            // Connection status
            ConnectionIndicator(state: monitor.state, showLabel: true)
        }
    }

    private func navItem(_ page: NavPage) -> some View {
        Button {
            HapticManager.selection()
            withAnimation(.spring(duration: 0.3)) {
                currentPage = page
                isOpen = false
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: page.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(currentPage == page ? Color.nixieAccent : .secondary)
                    .frame(width: 24)
                Text(page.label)
                    .font(NixieFont.body)
                    .foregroundStyle(currentPage == page ? Color.nixieAccent : .primary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background {
                if currentPage == page {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.nixieAccent.opacity(0.1))
                }
            }
        }
        .buttonStyle(.plain)
    }
}
