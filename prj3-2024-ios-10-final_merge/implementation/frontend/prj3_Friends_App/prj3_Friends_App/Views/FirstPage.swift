//
//  FirstPage.swift
//  prj3_Friends_App
//

import SwiftUI
import UserNotifications

struct FirstPageView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        NavigationStack {
            if authService.isLoggedIn {
                HomePage()
                    // Ask for notifications once the user knows what the app is
                    .task { await requestNotificationPermission() }
            } else {
                welcome
                    #if DEBUG
                    // `-startScreen login|register` opens a screen directly, for screenshots
                    .navigationDestination(isPresented: .constant(debugStartScreen != nil)) {
                        if debugStartScreen == "register" { RegistrationView() } else { LoginPage() }
                    }
                    #endif
            }
        }
    }

    private var welcome: some View {
        ZStack {
            PaperBackground()
            VStack(alignment: .leading, spacing: 0) {
                Text("FRIENDS")
                    .font(.system(size: 13, weight: .bold))
                    .tracking(4)
                    .foregroundStyle(Theme.ink)
                Spacer()
                EpisodeHeader(
                    episode: "Season 1 · Episode 1",
                    title: "The one where you find your people.",
                    subtitle: "Take a short personality test. We match you with a group nearby that still needs someone like you."
                )
                Spacer()
                VStack(spacing: 12) {
                    NavigationLink("Create account") { RegistrationView() }
                        .buttonStyle(InkButtonStyle())
                    NavigationLink("Log in") { LoginPage() }
                        .buttonStyle(InkButtonStyle(kind: .secondary))
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
        }
    }

    #if DEBUG
    private var debugStartScreen: String? { UserDefaults.standard.string(forKey: "startScreen") }
    #endif

    private func requestNotificationPermission() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            print("Notification permission request failed: \(error)")
        }
    }
}
