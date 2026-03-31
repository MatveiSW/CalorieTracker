import SwiftUI

enum AppDestination {
    case loading
    case main
    case paywall
}

@main
struct CalorieTrackerApp: App {
    @State private var destination: AppDestination = .loading

    var body: some Scene {
        WindowGroup {
            ZStack {
                switch destination {
                case .loading:
                    LoadingView(destination: $destination)
                        .transition(.opacity)
                case .main:
                    FoodListView()
                        .transition(.opacity)
                case .paywall:
                    PaywallView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.4), value: destination)
        }
    }
}

extension AppDestination: Equatable {}
