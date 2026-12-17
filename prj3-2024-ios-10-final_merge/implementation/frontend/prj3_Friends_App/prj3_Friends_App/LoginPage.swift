//
//  LoginPage.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 31/10/2024.
//

import SwiftUI

struct LoginPage: View {
    
    @StateObject private var authService = AuthService()
    @State private var email_address = ""
    @State private var password = ""
    @State private var errorMessage: String? = ""
    @State private var isAuthenticated: Bool = false
    @State private var isLoading = false
    
    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    EpisodeHeader(
                        episode: "Episode 2",
                        title: "The one where you come back.",
                        subtitle: "Log in to see your group."
                    )
                    .padding(.bottom, 12)

                    UnderlineField(label: "Email address", text: $email_address, contentType: .emailAddress)
                        .keyboardType(.emailAddress)
                    UnderlineField(label: "Password", text: $password, isSecure: true, contentType: .password)

                    if let errorMessage, !errorMessage.isEmpty {
                        FormError(message: errorMessage)
                    }

                    Button(isLoading ? "Logging in…" : "Log in", action: logIn)
                        .buttonStyle(InkButtonStyle())
                        .disabled(isLoading || email_address.isEmpty || password.isEmpty)
                        .padding(.top, 8)
                }
                .padding(28)
                .padding(.top, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .tint(Theme.ink)
        .navigationDestination(isPresented: $isAuthenticated) {
            HomePage()
        }
    }

    private func logIn() {
        errorMessage = nil
        isLoading = true
        authService.loginUser(email_address: email_address, password: password) { success in
            isLoading = false
            if success {
                isAuthenticated = true
            } else {
                errorMessage = authService.errorMessage ?? "Cannot authenticate user"
            }
        }
    }
}

#Preview {
    LoginPage()
}
