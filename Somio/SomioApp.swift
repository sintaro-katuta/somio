import SwiftUI

@main
struct SomioApp: App {
    @State private var store = AlarmStore()
    @AppStorage("hasCompletedSetup") private var hasCompletedSetup = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedSetup {
                    HomeView(store: store)
                } else {
                    OnboardingView(store: store) {
                        hasCompletedSetup = true
                    }
                }
            }
            .tint(.indigo)
        }
    }
}
