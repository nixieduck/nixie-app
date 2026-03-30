import SwiftUI

// Root layout: sidebar overlay + page content + floating orb

struct RootView: View {
    @State private var currentPage: NavPage = .dashboard
    @State private var isSidebarOpen: Bool = false
    @Environment(WakeWordService.self) var wakeWord
    @Environment(ConnectionMonitor.self) var monitor

    var body: some View {
        ZStack(alignment: .leading) {
            // Main content
            NavigationStack {
                pageContent
                    .navigationTitle(currentPage.label)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            menuButton
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            ConnectionIndicator(state: monitor.state)
                        }
                    }
            }

            // Dim overlay when sidebar is open
            if isSidebarOpen {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture { closeSidebar() }
                    .transition(.opacity)
                    .zIndex(1)
            }

            // Sidebar
            if isSidebarOpen {
                SidebarView(currentPage: $currentPage, isOpen: $isSidebarOpen)
                    .transition(.move(edge: .leading))
                    .zIndex(2)
                    .environment(monitor)
            }

            // Floating minimized orb
            FloatingOrbOverlay(currentPage: $currentPage)
                .zIndex(3)
                .allowsHitTesting(!isSidebarOpen)
        }
        .animation(.spring(duration: 0.35), value: isSidebarOpen)
        .gesture(edgeSwipeGesture)
    }

    // MARK: - Page Routing

    @ViewBuilder
    private var pageContent: some View {
        switch currentPage {
        case .dashboard: DashboardView()
        case .chat:      ChatView()
        case .home:      HomeView()
        case .terminal:  TerminalView()
        case .status:    StatusView()
        case .settings:  SettingsView()
        }
    }

    // MARK: - Sidebar Controls

    private var menuButton: some View {
        Button {
            HapticManager.impact(.light)
            withAnimation(.spring(duration: 0.35)) {
                isSidebarOpen.toggle()
            }
        } label: {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 18, weight: .medium))
        }
    }

    private func closeSidebar() {
        HapticManager.impact(.light)
        withAnimation(.spring(duration: 0.35)) {
            isSidebarOpen = false
        }
    }

    // Swipe from left edge to open sidebar
    private var edgeSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                let startX = value.startLocation.x
                let deltaX = value.translation.width
                if startX < 30 && deltaX > 60 && !isSidebarOpen {
                    HapticManager.impact(.light)
                    withAnimation(.spring(duration: 0.35)) { isSidebarOpen = true }
                } else if deltaX < -60 && isSidebarOpen {
                    closeSidebar()
                }
            }
    }
}
