import SwiftUI

@main
struct SomioApp: App {
    @State private var store = AlarmStore()
    @AppStorage("hasCompletedSetup") private var hasCompletedSetup = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                SomioTheme.mist.ignoresSafeArea()
                if hasCompletedSetup {
                    HomeView(store: store)
                } else {
                    OnboardingView(store: store) {
                        hasCompletedSetup = true
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .tint(.indigo)
        }
    }
}
