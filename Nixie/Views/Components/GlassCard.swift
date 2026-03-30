import SwiftUI

// Reusable glassmorphic card container

struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = NixieLayout.cornerRadius
    var padding: CGFloat = NixieLayout.cardPadding
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .glassCard(cornerRadius: cornerRadius, padding: padding)
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.caption.bold())
            .foregroundStyle(.secondary)
            .tracking(1.5)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Divider

struct NixieDivider: View {
    @Environment(\.colorScheme) var scheme

    var body: some View {
        Rectangle()
            .fill(scheme == .dark ? Color.darkDivider : Color.lightDivider)
            .frame(height: 0.5)
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let icon: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(.tertiary)
            Text(message)
                .font(NixieFont.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Loading View

struct LoadingView: View {
    var message: String = "One moment, sir..."

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(.nixieAccent)
            Text(message)
                .font(NixieFont.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Error Banner

struct ErrorBanner: View {
    let message: String
    var onRetry: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.statusOffline)
            Text(message)
                .font(NixieFont.caption)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let retry = onRetry {
                Button("Retry", action: retry)
                    .font(NixieFont.caption.bold())
                    .foregroundStyle(.nixieAccent)
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.statusOffline.opacity(0.12))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color.statusOffline.opacity(0.3), lineWidth: 0.5)
                }
        }
    }
}
