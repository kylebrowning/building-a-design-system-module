import SwiftUI
import LandmarksDomain
import DesignSystem

public struct LandmarkListView: View {
    @Environment(\.landmarkService) private var service

    public init() {}

    public var body: some View {
        Group {
            switch service.store.landmarks {
            case .idle, .loading:
                LoadingView("Loading landmarks...")
            case .failed:
                ErrorView("Couldn't load landmarks. Check your connection and try again.") {
                    Task { try? await service.fetchLandmarks() }
                }
            case .loaded(let landmarks) where landmarks.isEmpty:
                EmptyStateView(
                    title: "No Landmarks",
                    message: "Check back later for new landmarks to explore.",
                    systemImage: "map"
                )
            case .loaded(let landmarks):
                List(landmarks) { landmark in
                    NavigationLink(value: landmark) {
                        LandmarkRow(landmark: landmark)
                    }
                }
            }
        }
        .navigationTitle("Landmarks")
        .task { try? await service.fetchLandmarks() }
    }
}

struct LandmarkRow: View {
    let landmark: Landmark

    var body: some View {
        CardView {
            HStack {
                VStack(alignment: .leading) {
                    Text(landmark.name)
                        .font(.headline)
                    Text(landmark.park)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if landmark.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        LandmarkListView()
    }
    .environment(\.landmarkService, .preview)
}
