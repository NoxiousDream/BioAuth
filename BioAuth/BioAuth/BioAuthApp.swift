import SwiftUI

@main
struct BioAuthApp: App {
    @StateObject private var authViewModel = AuthenticationViewModel()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isAuthenticated {
                    MainView()
                        .transition(.opacity)
                } else {
                    LoginView(viewModel: authViewModel)
                        .transition(.opacity)
                }
            }
            .animation(.default, value: authViewModel.isAuthenticated)
        }
    }
}
