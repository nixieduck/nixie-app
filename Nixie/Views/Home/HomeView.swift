import SwiftUI

struct HomeView: View {
    @State private var vm = HomeViewModel()
    @Environment(\.colorScheme) var scheme

    var body: some View {
        Group {
            if vm.isLoading && vm.rooms.isEmpty {
                LoadingView()
            } else if vm.rooms.isEmpty {
                emptyState
            } else {
                roomList
            }
        }
        .background(scheme == .dark ? Color.darkBackground : Color.lightBackground)
        .task { await vm.load() }
        .refreshable { await vm.load() }
        .overlay(alignment: .bottom) {
            if let err = vm.errorMessage {
                ErrorBanner(message: err, onRetry: { Task { await vm.load() } })
                    .padding(.horizontal, NixieLayout.screenPadding)
                    .padding(.bottom, 100)
            }
        }
    }

    private var roomList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(vm.rooms) { room in
                    RoomCard(
                        room: room,
                        onToggle: { device in await vm.toggleDevice(device) },
                        onBrightness: { device, bri in await vm.setBrightness(device, brightness: bri) }
                    )
                }
            }
            .padding(NixieLayout.screenPadding)
            .padding(.bottom, 100)
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "house.fill",
            message: "Home controls are not available right now, sir."
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
