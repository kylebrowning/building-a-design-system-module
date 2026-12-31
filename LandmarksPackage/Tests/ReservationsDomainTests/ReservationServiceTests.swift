import ReservationsApi
import Testing
@testable import ReservationsDomain

@MainActor
@Test func fetchPutsReservationsInTheStore() async throws {
    let service = ReservationService(fetchAll: { Reservation.mocks })

    try await service.fetchReservations()

    #expect(service.store.reservations.value == Reservation.mocks)
}

@MainActor
@Test func failedRefreshKeepsTheReservations() async throws {
    struct Offline: Error {}
    let service = ReservationService(fetchAll: { throw Offline() })
    service.store.setReservations(Reservation.mocks)

    await #expect(throws: Offline.self) {
        try await service.fetchReservations()
    }

    #expect(service.store.reservations.value == Reservation.mocks)
}
