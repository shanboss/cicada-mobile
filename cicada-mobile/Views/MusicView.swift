//
//  MusicView.swift
//  cicada-mobile
//

import SwiftUI

struct MusicView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                CicadaTheme.background.ignoresSafeArea()

                VStack(spacing: 16) {
                    Image(systemName: "music.note")
                        .font(.system(size: 48))
                        .foregroundColor(CicadaTheme.accent)

                    Text("Music")
                        .font(CicadaTheme.title2)
                        .foregroundColor(CicadaTheme.textPrimary)

                    Text("Discover music from upcoming events.")
                        .font(CicadaTheme.body)
                        .foregroundColor(CicadaTheme.textSecondary).multilineTextAlignment(.center)
                }
            }
            .navigationTitle("Music")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

#Preview {
    MusicView()
}
