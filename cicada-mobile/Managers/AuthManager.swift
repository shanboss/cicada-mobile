import Foundation
import Supabase
import Observation
import AuthenticationServices


@Observable
final class AuthManager {
    var session: Session?
    var isInitializing: Bool = true
    
    var isSignedInOverride: Bool?
    var isSignedIn: Bool {
            isSignedInOverride ?? (session != nil)
        }

    init() {
        
        // Skip network/session loading in previews
                if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
                    return
                }
        
        Task {
            // load persisted session if it exists
            self.session = try? await supabase.auth.session
            await MainActor.run { self.isInitializing = false }
        }

        Task {
            // react to auth changes
            for await change in supabase.auth.authStateChanges {
                switch change.event {
                case .signedIn:
                    self.session = change.session
                case .signedOut:
                    self.session = nil
                default:
                    break
                }
            }
        }
    }

    @MainActor
    
    func handleOpenURL(_ url: URL) async {
        do {
            let session = try await supabase.auth.session(from: url)
            self.session = session
        } catch {
            print("Auth callback error:", error)
        }
    }
    
    func signOut() async {
        do {
            try await supabase.auth.signOut()
            self.session = nil
        } catch {
            print("Sign out error:", error)
        }
    }
    
    func signInWithMagicLink(email: String) async throws {
        try await supabase.auth.signInWithOTP(
            email: email,
            redirectTo: URL(string: "cicada://login-callback")
        )
    }
    
    func signUp(email: String, password: String) async throws {
        let session = try await supabase.auth.signUp(
            email: email,
            password: password
        )
        self.session = session.session
    }
    
    func signInWithGoogle() async throws {
            let newSession = try await supabase.auth.signInWithOAuth(
                provider: .google,
                redirectTo: URL(string: "cicada://login-callback")!
            ) { (webSession: ASWebAuthenticationSession) in
                // Optional: avoids sharing cookies with Safari (often nicer for testing)
                webSession.prefersEphemeralWebBrowserSession = true
            }

            self.session = newSession
        }
}

