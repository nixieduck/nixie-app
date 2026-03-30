import SwiftUI

struct NixieCommandTab: View {
    @Bindable var vm: TerminalViewModel

    var body: some View {
        VStack(spacing: 0) {
            outputList
            inputBar
        }
        .background(Color(hex: "#0D0D0D"))
    }

    // MARK: - Output List

    private var outputList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Welcome message
                    Text("Terminal ready, sir. Awaiting your command.")
                        .font(NixieFont.monoSmall)
                        .foregroundStyle(Color.nixieAccent)
                        .padding(.bottom, 8)

                    ForEach(vm.entries) { entry in
                        entryView(entry)
                            .id(entry.id)
                    }
                }
                .padding(16)
                .padding(.bottom, 20)
            }
            .onChange(of: vm.entries.count) { _, _ in
                if let last = vm.entries.last {
                    withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
        }
    }

    private func entryView(_ entry: TerminalEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            // Prompt line
            HStack(spacing: 8) {
                Text("nixie@home:~$")
                    .font(NixieFont.monoSmall)
                    .foregroundStyle(Color.nixieAccent)
                Text(entry.command)
                    .font(NixieFont.monoSmall)
                    .foregroundStyle(.white)
            }

            // Output
            if entry.isLoading {
                HStack(spacing: 6) {
                    ProgressView()
                        .scaleEffect(0.6)
                        .tint(.nixieAccent)
                    Text("Processing...")
                        .font(NixieFont.monoSmall)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text(entry.output)
                    .font(NixieFont.monoSmall)
                    .foregroundStyle(Color(hex: "#A8A8A8"))
                    .textSelection(.enabled)
            }
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 8) {
            Text("$")
                .font(NixieFont.mono.bold())
                .foregroundStyle(Color.nixieAccent)

            TextField("", text: $vm.currentInput)
                .font(NixieFont.mono)
                .foregroundStyle(.white)
                .autocorrectionDisabled()
                .autocapitalization(.none)
                .onSubmit { vm.execute() }

            if vm.isProcessing {
                ProgressView()
                    .scaleEffect(0.7)
                    .tint(.nixieAccent)
            } else {
                Button(action: vm.execute) {
                    Image(systemName: "return")
                        .font(.caption.bold())
                        .foregroundStyle(.nixieAccent)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(hex: "#1A1A1A"))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.darkDivider)
                .frame(height: 0.5)
        }
    }
}
