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
            SitcomBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("S01 · E02")
                        .font(Theme.typewriter(13))
                        .tracking(2)
                        .foregroundStyle(Theme.yellow)
                    EpisodeTitle(words: ["The", "One", "Where", "You", "Come", "Back"])
                    Text("Welcome back. Your group saved you a spot on the couch.")
                        .font(Theme.hand(19))
                        .foregroundStyle(Theme.cream)

                    SitcomField(label: "Email address", text: $email_address, contentType: .emailAddress)
                        .keyboardType(.emailAddress)
                    SitcomField(label: "Password", text: $password, isSecure: true, contentType: .password)

                    if let errorMessage, !errorMessage.isEmpty {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.yellow)
                    }

                    Button(isLoading ? "Brewing…" : "Log in", action: logIn)
                        .buttonStyle(SitcomButtonStyle())
                        .disabled(isLoading || email_address.isEmpty || password.isEmpty)
                        .opacity(email_address.isEmpty || password.isEmpty ? 0.6 : 1)
                }
                .padding(28)
                .padding(.top, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(Theme.yellow)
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
