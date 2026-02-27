import SwiftUI

#Preview("Buttons") {
    VStack(spacing: 16) {
        Button("Primary Action") {}
            .buttonStyle(.primary)

        Button("Secondary Action") {}
            .buttonStyle(.secondary)

        Button("Disabled") {}
            .buttonStyle(.primary)
            .disabled(true)
    }
    .padding()
}

#Preview("States") {
    VStack(spacing: 32) {
        LoadingView("Fetching data...")
        ErrorView("Something went wrong") {}
        EmptyStateView(
            title: "Nothing Here",
            message: "No items to display."
        )
    }
}

#Preview("Badges") {
    HStack(spacing: 8) {
        StatusBadge("Active", color: .green)
        StatusBadge("Pending", color: .orange)
        StatusBadge("Cancelled", color: .red)
    }
}
