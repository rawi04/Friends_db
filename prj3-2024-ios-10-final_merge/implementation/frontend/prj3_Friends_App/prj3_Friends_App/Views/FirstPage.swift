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
            SitcomBackground()
            VStack(alignment: .leading, spacing: 18) {
                Text("NOW SHOWING · SEASON 1")
                    .font(Theme.typewriter(13))
                    .tracking(2)
                    .foregroundStyle(Theme.yellow)
                EpisodeTitle(words: ["The", "One", "Where", "You", "Find", "Your", "Friends"], size: 40)
                Text("Take the personality test, find a group nearby and meet up for coffee.")
                    .font(Theme.hand(20))
                    .foregroundStyle(Theme.cream)
                Spacer()
                CouchView().frame(maxWidth: .infinity)
                VStack(spacing: 12) {
                    NavigationLink("Log in") { LoginPage() }
                        .buttonStyle(SitcomButtonStyle())
                    NavigationLink("Join the cast") { RegistrationView() }
                        .buttonStyle(SitcomButtonStyle(kind: .secondary))
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 32)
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
