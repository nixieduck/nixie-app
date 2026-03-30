import SwiftUI

enum TerminalTab: String, CaseIterable {
    case nixie = "Nixie"
    case ssh   = "SSH"
}

struct TerminalView: View {
    @State private var activeTab: TerminalTab = .nixie
    @State private var vm = TerminalViewModel()
    @Environment(SSHService.self) var sshService

    var body: some View {
        VStack(spacing: 0) {
            // Tab picker
            tabPicker

            // Tab content — dark background always
            Group {
                switch activeTab {
                case .nixie:
                    NixieCommandTab(vm: vm)
                case .ssh:
                    SSHTab()
                        .environment(sshService)
                }
            }
        }
        .background(Color(hex: "#0D0D0D"))
        .ignoresSafeArea(edges: .bottom)
    }

    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(TerminalTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        activeTab = tab
                    }
                    HapticManager.selection()
                } label: {
                    Text(tab.rawValue)
                        .font(NixieFont.caption.bold())
                        .foregroundStyle(activeTab == tab ? Color.nixieAccent : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) {
                            if activeTab == tab {
                                Rectangle()
                                    .fill(Color.nixieAccent)
                                    .frame(height: 1.5)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .background(Color(hex: "#1A1A1A"))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.darkDivider)
                .frame(height: 0.5)
        }
    }
}
