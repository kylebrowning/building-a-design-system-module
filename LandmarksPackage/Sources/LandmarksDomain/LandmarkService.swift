import Foundation
import LandmarksApi
import Toolkit

public struct LandmarkService: Sendable {
    public let store: LandmarkStore
    public var fetchLandmarks: @Sendable () async throws -> Void
    public var toggleFavorite: @Sendable (Landmark.ID) async throws -> Void

    public init(
        store: LandmarkStore,
        fetchLandmarks: @escaping @Sendable () async throws -> Void,
        toggleFavorite: @escaping @Sendable (Landmark.ID) async throws -> Void
    ) {
        self.store = store
        self.fetchLandmarks = fetchLandmarks
        self.toggleFavorite = toggleFavorite
    }
}

// MARK: - Shared store logic

extension LandmarkService {
    init(
        fetchAll: @escaping @Sendable () async throws -> [Landmark],
        sendToggle: @escaping @Sendable (Landmark.ID) async throws -> Landmark
    ) {
        let store = LandmarkStore()
        self.init(
            store: store,
            fetchLandmarks: {
                await store.setLoading()
                do {
                    let landmarks = try await fetchAll()
                    await store.setLandmarks(landmarks)
                } catch {
                    await store.setError(error)
                    throw error
                }
            },
            toggleFavorite: { id in
                let landmark = try await sendToggle(id)
                await store.replace(landmark)
            }
        )
    }
}

// MARK: - Live

extension LandmarkService {
    public static func live(
        client: NetworkClient,
        baseURL: URL
    ) -> LandmarkService {
        LandmarkService(
            fetchAll: {
                let apiModels = try await client.get(
                    baseURL, LandmarkEndpoints.list()
                )
                return apiModels.compactMap(\.domainModel)
            },
            sendToggle: { id in
                let apiModel = try await client.put(
                    baseURL, LandmarkEndpoints.toggleFavorite(id: id)
                )
                guard let landmark = apiModel.domainModel else {
                    throw LandmarkError.invalidData
                }
                return landmark
            }
        )
    }
}

// MARK: - Mock, preview, and unimplemented

actor MockLandmarkBackend {
    private var landmarks = Landmark.mocks
    private let latency: Duration

    init(latency: Duration) {
        self.latency = latency
    }

    func all() async throws -> [Landmark] {
        try await Task.sleep(for: latency)
        return landmarks
    }

    func toggleFavorite(_ id: Landmark.ID) async throws -> Landmark {
        try await Task.sleep(for: latency)
        guard let index = landmarks.firstIndex(where: { $0.id == id }) else {
            throw LandmarkError.notFound
        }
        landmarks[index].isFavorite.toggle()
        return landmarks[index]
    }
}

extension LandmarkService {
    public static var mock: LandmarkService {
        mock(latency: .milliseconds(200))
    }

    static func mock(latency: Duration) -> LandmarkService {
        let backend = MockLandmarkBackend(latency: latency)
        return LandmarkService(
            fetchAll: { try await backend.all() },
            sendToggle: { id in try await backend.toggleFavorite(id) }
        )
    }

    @MainActor
    public static var preview: LandmarkService {
        let service = mock(latency: .zero)
        service.store.setLandmarks(Landmark.mocks)
        return service
    }

    public static let unimplemented = LandmarkService(
        store: LandmarkStore(),
        fetchLandmarks: { fatalError("unimplemented: LandmarkService.fetchLandmarks") },
        toggleFavorite: { _ in fatalError("unimplemented: LandmarkService.toggleFavorite") }
    )
}

// MARK: - Scenarios

extension LandmarkService {
    /// A server that has no landmarks.
    public static var empty: LandmarkService {
        LandmarkService(
            fetchAll: { [] },
            sendToggle: { _ in throw LandmarkError.notFound }
        )
    }

    /// A device that has no connection.
    public static var offline: LandmarkService {
        LandmarkService(
            fetchAll: { throw LandmarkError.networkError(URLError(.notConnectedToInternet)) },
            sendToggle: { _ in throw LandmarkError.networkError(URLError(.notConnectedToInternet)) }
        )
    }
}
