import Testing
@testable import LandmarksDomain

@MainActor
struct LandmarkServiceTests {
    @Test func fetchPutsTheLandmarksInTheStore() async throws {
        let service = LandmarkService.mock(latency: .zero)

        try await service.fetchLandmarks()

        #expect(service.store.landmarks.value == Landmark.mocks)
    }

    @Test func toggleFavoriteUpdatesTheStoreAndTheMockBackend() async throws {
        let service = LandmarkService.mock(latency: .zero)
        let landmark = try #require(Landmark.mocks.first)
        try await service.fetchLandmarks()

        try await service.toggleFavorite(landmark.id)
        let afterToggle = service.store.landmarks.value?.first { $0.id == landmark.id }
        #expect(afterToggle?.isFavorite == !landmark.isFavorite)

        // The mock backend keeps the change, so a reload does not undo it.
        try await service.fetchLandmarks()
        let afterReload = service.store.landmarks.value?.first { $0.id == landmark.id }
        #expect(afterReload?.isFavorite == !landmark.isFavorite)
    }

    @Test func previewFillsTheStoreImmediately() {
        let service = LandmarkService.preview

        #expect(service.store.landmarks.value == Landmark.mocks)
    }
}
