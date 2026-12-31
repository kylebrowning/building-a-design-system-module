import Observation
import Toolkit

/// Holds the reservations for the app. Only the service can change them.
@MainActor
@Observable
public final class ReservationStore {
    public private(set) var reservations: LoadingState<[Reservation]> = .idle

    nonisolated public init() {}

    func setLoading() {
        // Keep the reservations on screen during a refresh.
        if reservations.value == nil { reservations = .loading }
    }

    func setReservations(_ value: [Reservation]) {
        reservations = .loaded(value)
    }

    func setError(_ error: Error) {
        if reservations.value == nil { reservations = .failed(error) }
    }
}
