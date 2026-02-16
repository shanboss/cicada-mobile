//
//  MainTabView.swift
//  cicada-mobile
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            EventsView()
                .tabItem {
                    Label("Events", systemImage: "calendar")
                }

            TicketsView()
                .tabItem {
                    Label("Tickets", systemImage: "ticket")
                }

            MusicView()
                .tabItem {
                    Label("Music", systemImage: "music.note")
                }

            AccountView()
                .tabItem {
                    Label("Account", systemImage: "gearshape")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .tint(CicadaTheme.accent)
    }
}

#Preview {
    MainTabView().preferredColorScheme(.dark)
        .environment(AuthManager())
}
