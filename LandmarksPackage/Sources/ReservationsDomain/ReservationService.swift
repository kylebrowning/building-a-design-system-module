import Foundation
import ReservationsApi
import Toolkit

public struct ReservationService: Sendable {
    public let store: ReservationStore
    public var fetchReservations: @Sendable () async throws -> Void

    public init(
        store: ReservationStore,
        fetchReservations: @escaping @Sendable () async throws -> Void
    ) {
        self.store = store
        self.fetchReservations = fetchReservations
    }
}

extension ReservationService {
    init(fetchAll: @escaping @Sendable () async throws -> [Reservation]) {
        let store = ReservationStore()
        self.init(
            store: store,
            fetchReservations: {
                await store.setLoading()
                do {
                    let reservations = try await fetchAll()
                    await store.setReservations(reservations)
                } catch {
                    await store.setError(error)
                    throw error
                }
            }
        )
    }
}

// MARK: - Live

extension ReservationService {
    public static func live(
        client: NetworkClient,
        baseURL: URL
    ) -> ReservationService {
        ReservationService(fetchAll: {
            let apiModels = try await client.get(
                baseURL, ReservationEndpoints.list()
            )
            return apiModels.compactMap(\.domainModel)
        })
    }
}

// MARK: - Mock

extension ReservationService {
    public static var mock: ReservationService {
        ReservationService(fetchAll: {
            try await Task.sleep(for: .milliseconds(200))
            return Reservation.mocks
        })
    }

    @MainActor
    public static var preview: ReservationService {
        let service = ReservationService(fetchAll: { Reservation.mocks })
        service.store.setReservations(Reservation.mocks)
        return service
    }

    public static let unimplemented = ReservationService(
        store: ReservationStore(),
        fetchReservations: { fatalError("unimplemented: ReservationService.fetchReservations") }
    )
}

// MARK: - Scenarios

extension ReservationService {
    /// A server that has no reservations.
    public static var empty: ReservationService {
        ReservationService(fetchAll: { [] })
    }
}
