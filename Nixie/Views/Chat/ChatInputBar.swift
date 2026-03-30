import SwiftUI

struct ChatInputBar: View {
    @Binding var text: String
    var isStreaming: Bool
    var onSend: () -> Void
    var onMic: () -> Void
    var onCancel: () -> Void

    @FocusState private var isFocused: Bool
    @Environment(\.colorScheme) var scheme

    var body: some View {
        HStack(spacing: 12) {
            // Text field
            TextField("Ask Nixie...", text: $text, axis: .vertical)
                .font(NixieFont.body)
                .lineLimit(1...5)
                .focused($isFocused)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule()
                                .strokeBorder(
                                    Color.white.opacity(scheme == .dark ? 0.12 : 0.08),
                                    lineWidth: 0.5
                                )
                        }
                }
                .onSubmit { if !text.isEmpty { onSend() } }

            // Mic button (push-to-talk)
            if !isStreaming {
                Button(action: onMic) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 36, height: 36)
                        .background {
                            Circle().fill(.ultraThinMaterial)
                        }
                }
                .buttonStyle(.plain)
            }

            // Send / Cancel button
            Button {
                isStreaming ? onCancel() : onSend()
            } label: {
                Image(systemName: isStreaming ? "stop.fill" : "arrow.up")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background {
                        Circle()
                            .fill(canSend ? Color.nixieAccent : Color.gray.opacity(0.4))
                    }
            }
            .buttonStyle(.plain)
            .disabled(!canSend && !isStreaming)
            .animation(.easeInOut(duration: 0.2), value: canSend)
        }
        .padding(.horizontal, NixieLayout.screenPadding)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            NixieDivider()
        }
    }

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
