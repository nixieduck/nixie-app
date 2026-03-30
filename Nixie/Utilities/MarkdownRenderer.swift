import SwiftUI

// Lightweight Markdown → AttributedString renderer.
// Supports: **bold**, *italic*, `inline code`, ``` code blocks, - lists

struct MarkdownRenderer {

    static func render(_ text: String) -> AttributedString {
        // Try the built-in AttributedString Markdown parser first (iOS 15+)
        if let attributed = try? AttributedString(
            markdown: text,
            options: AttributedString.MarkdownParsingOptions(
                interpretedSyntax: .inlineOnlyPreservingWhitespace
            )
        ) {
            return attributed
        }
        // Fallback: plain text
        return AttributedString(text)
    }
}

// MARK: - Markdown Text View

struct MarkdownText: View {
    let text: String
    var font: Font = NixieFont.body
    var color: Color = .primary

    var body: some View {
        Text(MarkdownRenderer.render(text))
            .font(font)
            .foregroundColor(color)
    }
}

// MARK: - Code Block View

struct CodeBlockView: View {
    let code: String
    @Environment(\.colorScheme) var scheme

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Text(code)
                .font(NixieFont.monoSmall)
                .foregroundColor(scheme == .dark ? .darkText : .lightText)
                .padding(12)
        }
        .background {
            RoundedRectangle(cornerRadius: 8)
                .fill(scheme == .dark ? Color(hex: "#1E1E1E") : Color(hex: "#F0F0F0"))
        }
    }
}
