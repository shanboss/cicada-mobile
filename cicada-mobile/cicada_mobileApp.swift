//
//  cicada_mobileApp.swift
//  cicada-mobile
//
//  Created by Manu Shanbhog  on 2/13/26.
//

import SwiftUI

@main
struct cicada_mobileApp: App {
    @State private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(authManager)
                .preferredColorScheme(.dark)
                .onOpenURL { url in
                    Task { await authManager.handleOpenURL(url) }
                }
        }
    }
}
