import SwiftUI
import ReservationsDomain
import LandmarksDomain
import DesignSystem

public struct ReservationListView: View {
    @Environment(\.reservationService) private var reservationService
    @Environment(\.landmarkService) private var landmarkService

    public init() {}

    public var body: some View {
        Group {
            switch reservationService.store.reservations {
            case .idle, .loading:
                LoadingView("Loading reservations...")
            case .failed:
                ErrorView("Couldn't load reservations. Check your connection and try again.") {
                    Task { try? await reservationService.fetchReservations() }
                }
            case .loaded(let reservations) where reservations.isEmpty:
                EmptyStateView(
                    title: "No Reservations",
                    message: "Book a campsite to get started.",
                    systemImage: "calendar"
                )
            case .loaded(let reservations):
                List(reservations) { reservation in
                    ReservationRow(
                        reservation: reservation,
                        landmarkName: landmarkName(for: reservation)
                    )
                }
            }
        }
        .navigationTitle("Reservations")
        .task { try? await reservationService.fetchReservations() }
        .task { try? await landmarkService.fetchLandmarks() }
    }

    private func landmarkName(for reservation: Reservation) -> String? {
        landmarkService.store.landmarks.value?
            .first { $0.id == reservation.landmarkId }?
            .name
    }
}

struct ReservationRow: View {
    let reservation: Reservation
    let landmarkName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(landmarkName ?? "Unknown Landmark")
                .font(.headline)
            Text(reservation.startDate.formatted(date: .abbreviated, time: .omitted))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            StatusBadge(
                reservation.status.rawValue.capitalized,
                color: statusColor
            )
        }
    }

    private var statusColor: Color {
        switch reservation.status {
        case .confirmed: .green
        case .pending: .orange
        case .cancelled: .red
        }
    }
}

#Preview {
    NavigationStack {
        ReservationListView()
    }
    .environment(\.reservationService, .preview)
    .environment(\.landmarkService, .preview)
}
