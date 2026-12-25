// Adapted from Simon Ng's LiveTextDemo.
import SwiftUI

@main
struct WiqaApp: App {
    @AppStorage("hasSeenOnboarding") private var started = false

    init() {
        #if DEBUG && targetEnvironment(simulator)
        // Start each UI test with a known profile.
        if CommandLine.arguments.contains("-wiqaDemo") {
            UserDefaults.standard.removeObject(forKey: "hasSeenOnboarding")
            UserDefaults.standard.removeObject(forKey: "SelectedAllergies")
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if started { ContentView() } else { OnboardingView() }
            }
            .tint(Color("green2"))
        }
    }
}
