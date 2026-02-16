//
//  ProfileView.swift
//  cicada-mobile
//

import SwiftUI
import UIKit
internal import Auth
internal import PostgREST
import Supabase

struct ProfileView: View {
    @Environment(AuthManager.self) private var auth

    @State var username = ""
    @State var fullName = ""
    @State var website = ""
    @State var email = ""
    @State private var isEditing = false

    @State var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                CicadaTheme.background.ignoresSafeArea()

                if isEditing {
                    editingForm
                } else {
                    displayList
                }

                if isLoading {
                    Color.black.opacity(0.2)
                        .ignoresSafeArea()
                    ProgressView()
                        .tint(CicadaTheme.accent)
                        .scaleEffect(1.1)
                }
            }
            .navigationTitle("Profile")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !isEditing {
                        Button("Edit") { isEditing = true }
                    }
                }
            }
        }
    }
}

private extension ProfileView {
    @ViewBuilder
    var editingForm: some View {
        Form {
            Section("Edit profile") {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                TextField("Website", text: $website)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .font(CicadaTheme.footnote)
                        .foregroundStyle(.red)
                }
            }

            if let successMessage {
                Section {
                    Text(successMessage)
                        .font(CicadaTheme.footnote)
                        .foregroundStyle(.green)
                }
            }
        }
        .disabled(isLoading)

        HStack(spacing: 12) {
            Button(role: .cancel) {
                Task {
                    isEditing = false
                    await loadProfile()
                }
            } label: {
                Text("Cancel")
                    .font(CicadaTheme.body.bold())
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button {
                Task {
                    await saveProfile()
                    isEditing = false
                }
            } label: {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Save")
                        .font(CicadaTheme.body.bold())
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(CicadaTheme.accent)
        }
        .padding([.horizontal, .bottom])
    }

    @ViewBuilder
    var displayList: some View {
        List {
            Section("Profile") {
                LabeledContent("Username", value: username.isEmpty ? "—" : username)
                LabeledContent("Email", value: email.isEmpty ? "—" : email)
                LabeledContent("Website", value: website.isEmpty ? "—" : website)
            }



            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .font(CicadaTheme.footnote)
                        .foregroundStyle(.red)
                }
            }

            if let successMessage {
                Section {
                    Text(successMessage)
                        .font(CicadaTheme.footnote)
                        .foregroundStyle(.green)
                }
            }
        }
        .disabled(isLoading)
    }
}

private extension ProfileView {
    struct Profile: Codable {
        var id: UUID
        var username: String?
        var full_name: String?
        var website: String?
    }

    func loadProfile() async {
        guard let userID = auth.session?.user.id else { return }
        email = auth.session?.user.email ?? ""
        isLoading = true
        errorMessage = nil
        successMessage = nil
        do {
            // Replace this with your Supabase client access if different in your app.
            // We assume a `supabase` global or singleton is available.
            let idString = userID.uuidString
            let data: [Profile] = try await supabase
                .from("profiles")
                .select()
                .eq("id", value: idString)
                .limit(1)
                .execute()
                .value

            if let profile = data.first {
                username = profile.username ?? ""
                fullName = profile.full_name ?? ""
                website = profile.website ?? ""
            }
        } catch {
            errorMessage = "Failed to load profile: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func saveProfile() async {
        guard let userID = auth.session?.user.id else { return }
        isLoading = true
        errorMessage = nil
        successMessage = nil
        do {
            let payload = Profile(
                id: userID,
                username: username.isEmpty ? nil : username,
                full_name: fullName.isEmpty ? nil : fullName,
                website: website.isEmpty ? nil : website
            )

            _ = try await supabase
                .from("profiles")
                .upsert(payload, onConflict: "id")
                .select()
                .execute()

            successMessage = "Profile saved"
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
        }
        isLoading = false
    }

}

#Preview {
    ProfileView()
        .environment(AuthManager())

}
