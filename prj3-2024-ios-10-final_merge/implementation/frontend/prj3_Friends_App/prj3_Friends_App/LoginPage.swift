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
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                // Background Image
                Image("Loginpage")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                // Back Button
                VStack {
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image("back_button")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 35)
                                .padding(.horizontal, 25)
                                .padding(.top, 55)
                        }
                        Spacer()
                            .navigationBarBackButtonHidden(true)
                    }
                    Spacer()
                }
                
                VStack(spacing: 20) {
                    // Email Field
                    VStack(alignment: .leading) {
                        TextField("Email Address", text: $email_address)
                            .padding(15)
                            .foregroundColor(.black)
                            .background(Color.white.opacity(1))
                            .cornerRadius(17)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 27)
                            .padding(.bottom, 10)
                            .textInputAutocapitalization(.never)
                    }
                    
                    // Password Field
                    VStack(alignment: .leading) {
                        SecureField("Password", text: $password)
                            .padding(15)
                            .background(Color.white.opacity(1))
                            .foregroundColor(.black)
                            .cornerRadius(17)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 27)
                            .padding(.bottom, 20)
                            .textInputAutocapitalization(.never)
                    }
                    
                    // Login Button
                    Button(action: {
                        authService.loginUser(email_address: email_address, password: password) { success in
                            if success {
                                isAuthenticated = true
                            } else {
                                errorMessage = authService.errorMessage ?? "Cannot authenticate user"
                            }
                        }
                    }) {
                        Text("Log in")
                            .frame(width: 162, height: 13)
                            .padding()
                            .background(Color.white.opacity(0.77))
                            .foregroundColor(.black)
                            .cornerRadius(25)
                    }
                    
                    // Error Message
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding(.top, 10)
                    }
                }
                .padding(.top, 360)
                
                // Use navigationDestination with NavigationStack
                .navigationDestination(isPresented: $isAuthenticated) {
                    HomePage()  // This is the destination view
                }
            }
        }
    }
    
   
}

#Preview {
    LoginPage()
}
