import SwiftUI
import LandmarksDomain
import LandmarksFeature

@main
struct LandmarksPreviewApp: App {
    @State private var scenario: Scenario = .normal

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                VStack {
                    Picker("Scenario", selection: $scenario) {
                        ForEach(Scenario.allCases, id: \.self) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    LandmarkListView()
                }
            }
            .environment(\.landmarkService, scenario.service)
        }
    }
}

enum Scenario: String, CaseIterable {
    case normal = "Normal"
    case empty = "Empty"
    case error = "Error"

    var service: LandmarkService {
        switch self {
        case .normal:
            return .mock
        case .empty:
            return LandmarkService(
                fetchLandmarks: { [] },
                fetchLandmark: { _ in throw LandmarkError.notFound },
                fetchLandmarksByCategory: { _ in [] },
                toggleFavorite: { _ in throw LandmarkError.notFound }
            )
        case .error:
            return LandmarkService(
                fetchLandmarks: { throw LandmarkError.networkError(
                    URLError(.notConnectedToInternet)
                )},
                fetchLandmark: { _ in throw LandmarkError.networkError(
                    URLError(.notConnectedToInternet)
                )},
                fetchLandmarksByCategory: { _ in throw LandmarkError.networkError(
                    URLError(.notConnectedToInternet)
                )},
                toggleFavorite: { _ in throw LandmarkError.networkError(
                    URLError(.notConnectedToInternet)
                )}
            )
        }
    }
}
