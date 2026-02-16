import SwiftUI
import Supabase

struct ContentView: View {
    @Environment(AuthManager.self) var authManager

    var body: some View {
        Group {
            if authManager.session != nil {
                MainTabView()
            } else {
                LandingView()
            }
        }
        .onOpenURL { url in
                    Task { await authManager.handleOpenURL(url) }
                }
    }
}
#Preview {
    ContentView()
        .environment(AuthManager())
}
