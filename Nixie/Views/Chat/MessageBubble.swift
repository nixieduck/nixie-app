import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage
    var onDelete: (() -> Void)? = nil
    var onRetry: (() -> Void)? = nil
    var onCopy: (() -> Void)? = nil

    @Environment(\.colorScheme) var scheme

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 60) }

            // Avatar (Nixie only)
            if !isUser {
                NixieOrb(state: message.isStreaming ? .speaking : .idle, size: 28)
                    .padding(.bottom, 4)
            }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                bubbleContent
                timestamp
            }

            if !isUser { Spacer(minLength: 60) }
        }
        .contextMenu {
            contextMenuItems
        }
    }

    // MARK: - Bubble

    private var bubbleContent: some View {
        Group {
            if message.isStreaming && message.content.isEmpty {
                typingIndicator
            } else {
                MarkdownText(text: message.content)
                    .textSelection(.enabled)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(bubbleBackground)
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(
                            Color.white.opacity(scheme == .dark ? 0.1 : 0.06),
                            lineWidth: 0.5
                        )
                }
        }
        .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
    }

    private var bubbleBackground: some ShapeStyle {
        if isUser {
            return AnyShapeStyle(.ultraThinMaterial)
        } else {
            // Warm tint for Nixie messages
            return AnyShapeStyle(
                LinearGradient(
                    colors: [
                        Color.nixieAccent.opacity(0.08),
                        (scheme == .dark ? Color.darkSurface : Color.lightSurface).opacity(0.9)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    private var typingIndicator: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                TypingDot(delay: Double(i) * 0.15)
            }
        }
        .padding(.vertical, 4)
    }

    private var timestamp: some View {
        Text(message.timestamp, style: .time)
            .font(.system(size: 10))
            .foregroundStyle(.tertiary)
    }

    // MARK: - Context Menu

    @ViewBuilder
    private var contextMenuItems: some View {
        Button {
            UIPasteboard.general.string = message.content
            onCopy?()
        } label: {
            Label("Copy", systemImage: "doc.on.doc")
        }

        if isUser {
            Button { onRetry?() } label: {
                Label("Retry", systemImage: "arrow.clockwise")
            }
        }

        Button(role: .destructive) { onDelete?() } label: {
            Label("Delete", systemImage: "trash")
        }
    }
}

// MARK: - Typing Dot

private struct TypingDot: View {
    let delay: Double
    @State private var isAnimating = false

    var body: some View {
        Circle()
            .fill(Color.nixieAccent.opacity(0.7))
            .frame(width: 6, height: 6)
            .scaleEffect(isAnimating ? 1.3 : 0.7)
            .opacity(isAnimating ? 1.0 : 0.4)
            .animation(
                .easeInOut(duration: 0.5)
                    .repeatForever(autoreverses: true)
                    .delay(delay),
                value: isAnimating
            )
            .onAppear { isAnimating = true }
    }
}
