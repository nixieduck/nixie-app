import SwiftUI

struct ChatView: View {
    @State private var vm = ChatViewModel()
    @Environment(WakeWordService.self) var wakeWord
    @Environment(ZeroClawService.self) var zeroclaw
    @Environment(\.colorScheme) var scheme

    var body: some View {
        ZStack {
            // Background
            (scheme == .dark ? Color.darkBackground : Color.lightBackground)
                .ignoresSafeArea()

            // Orb background glow
            VStack {
                Spacer()
                OrbGlowBackground(intensity: 0.12)
                    .frame(height: 300)
                    .ignoresSafeArea(edges: .bottom)
            }

            VStack(spacing: 0) {
                // Message list
                messageList

                // Expanded orb + input bar
                VStack(spacing: 0) {
                    expandedOrb
                    ChatInputBar(
                        text: $vm.inputText,
                        isStreaming: vm.isStreaming,
                        onSend: { vm.send() },
                        onMic: { /* push-to-talk handled by WakeWordService */ },
                        onCancel: { vm.cancelStream() }
                    )
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !vm.messages.isEmpty {
                    Button {
                        vm.clearConversation()
                        HapticManager.impact(.medium)
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                    }
                    .foregroundStyle(.secondary)
                }
            }
        }
        .onAppear {
            // Wire wake word utterances to chat
            wakeWord.onUtteranceDetected = { [vm] utterance in
                vm.sendFromWakeWord(utterance)
            }
        }
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    if vm.messages.isEmpty {
                        emptyState
                            .padding(.top, 60)
                    } else {
                        ForEach(vm.messages) { msg in
                            MessageBubble(
                                message: msg,
                                onDelete: { vm.deleteMessage(msg) },
                                onRetry:  { vm.retryMessage(msg) },
                                onCopy:   { }
                            )
                            .id(msg.id)
                        }
                    }
                }
                .padding(.horizontal, NixieLayout.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 8)
            }
            .onChange(of: vm.messages.count) { _, _ in
                if let last = vm.messages.last {
                    withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
            .onChange(of: vm.messages.last?.content) { _, _ in
                if let last = vm.messages.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            NixieOrb(state: .idle, size: 60)
            Text("Standing by, sir.\nWhat can I assist with?")
                .font(NixieFont.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Expanded Orb

    private var expandedOrb: some View {
        ZStack {
            OrbGlowBackground(intensity: wakeWord.orbState == .idle ? 0.1 : 0.2)
                .frame(width: NixieLayout.orbExpandedSize * 2,
                       height: NixieLayout.orbExpandedSize * 2)

            NixieOrb(
                state: wakeWord.orbState,
                size: NixieLayout.orbExpandedSize,
                micLevel: wakeWord.micLevel
            )
        }
        .frame(height: NixieLayout.orbExpandedSize + 40)
        .padding(.top, 8)
    }
}
