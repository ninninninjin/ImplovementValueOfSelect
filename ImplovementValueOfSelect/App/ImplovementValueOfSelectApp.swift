import SwiftUI

@main
struct ImplovementValueOfSelectApp: App {
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isLoggedIn {
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .environment(authViewModel)
        }
    }
}
