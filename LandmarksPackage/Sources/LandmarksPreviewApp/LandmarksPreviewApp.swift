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
                        ForEach(Scenario.allCases, id: \.self) { scenario in
                            Text(scenario.rawValue).tag(scenario)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    // The new ID makes a new view, which loads its own data
                    ScenarioView(scenario: scenario)
                        .id(scenario)
                }
            }
        }
    }
}

struct ScenarioView: View {
    @State private var service: LandmarkService

    init(scenario: Scenario) {
        _service = State(initialValue: scenario.makeService())
    }

    var body: some View {
        LandmarkListView()
            .environment(\.landmarkService, service)
    }
}

enum Scenario: String, CaseIterable {
    case normal = "Normal"
    case empty = "Empty"
    case error = "Error"

    func makeService() -> LandmarkService {
        switch self {
        case .normal: .mock
        case .empty: .empty
        case .error: .offline
        }
    }
}
