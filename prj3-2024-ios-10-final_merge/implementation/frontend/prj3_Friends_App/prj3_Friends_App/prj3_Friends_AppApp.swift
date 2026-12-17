//
//  prj3_Friends_AppApp.swift
//  prj3_Friends_App
//
//  Created by Seraphina Waider on 29.10.24.
//

import SwiftUI
import SwiftData

@main
struct prj3_Friends_AppApp: App {
    @StateObject private var authService = AuthService()
    @UIApplicationDelegateAdaptor private var appDelegate: CustomAppDelegate
    
    var body: some Scene {
        WindowGroup {
            FirstPageView()
                .tint(Theme.purple)
                .environmentObject(authService)
                .onAppear {
                    appDelegate.app = self
                    authService.initialise()
                }
        }
    }
}
