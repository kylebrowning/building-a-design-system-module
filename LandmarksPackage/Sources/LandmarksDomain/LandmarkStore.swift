import Foundation
import Observation
import Toolkit

@MainActor
@Observable
public final class LandmarkStore {
    public private(set) var landmarks: LoadingState<[Landmark]> = .idle

    nonisolated public init() {}

    public var featured: [Landmark] {
        landmarks.value?.filter(\.isFeatured) ?? []
    }

    public func landmarks(in category: Category) -> [Landmark] {
        landmarks.value?.filter { $0.category == category } ?? []
    }

    func setLoading() {
        // Keep the landmarks on screen during a refresh.
        if landmarks.value == nil { landmarks = .loading }
    }

    func setLandmarks(_ value: [Landmark]) {
        landmarks = .loaded(value)
    }

    func setError(_ error: Error) {
        if landmarks.value == nil { landmarks = .failed(error) }
    }

    func replace(_ landmark: Landmark) {
        guard var all = landmarks.value,
              let index = all.firstIndex(where: { $0.id == landmark.id })
        else { return }
        all[index] = landmark
        landmarks = .loaded(all)
    }
}
