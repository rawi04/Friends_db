import SwiftUI

struct RegistrationView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var email_address = ""
    @State private var password = ""
    @State private var confirm_password = ""
    @State private var error_message = ""
    @State private var date_of_birth = Date()
    @State private var isAuthenticated: Bool = false
    @StateObject private var authService = AuthService()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Image("friendWall")
                    .resizable()
                    .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    // Back button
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
                        
                        // Email Field
                        TextField("Email Address", text: $email_address)
                            .padding(15)
                            .background(Color.white)
                            .foregroundColor(Color.black)
                            .cornerRadius(17)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 25)
                            .fontWeight(.medium)
                            .padding(.bottom, 1)
                            .textInputAutocapitalization(.never)
                        
                        // Password Field
                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(17)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 25)
                            .padding(.top, 10)
                            .padding(.bottom, 1)
                            .textContentType(.none)
                            .textInputAutocapitalization(.never)
                        
                        
                        // Confirm Password Field
                        SecureField("Confirm Password", text: $confirm_password)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(17)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 25)
                            .padding(.top, 10)
                            .padding(.bottom, 10)
                            .textContentType(.none)
                            .textInputAutocapitalization(.never)
                        
                        // Date Picker
                        DatePicker(
                            "Date Of Birth",
                            selection: $date_of_birth,
                            in: ...Date(),
                            displayedComponents: [.date]
                        )
                        .padding()
                        .background(Color(red: 228/255, green: 202/255, blue: 47/255))
                        .foregroundColor(.black)
                        .cornerRadius(17)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 25)
                        .fontWeight(.semibold)
                        
                        // Error Message
                        Text(error_message)
                            .font(.callout)
                            .fontWeight(.medium)
                            .foregroundStyle(.red)
                            .padding(.top, 5)
                            .padding(.bottom, 5)
                        
                    }
                    
                    Button(action: {
                        if confirm_password != password {
                            error_message = "Password does not match"
                            return
                        }
                        
                        guard checkEmail(email: email_address) else {
                            error_message = "Invalid email format"
                            return
                        }
                        
                        guard checkAge(date: date_of_birth) else {
                            error_message = "You must be older than 14"
                            return
                        }
                        
                        error_message = ""
                        
                        let backendURL = URL(string: Constants.server + "/register")!
                        var request = URLRequest(url: backendURL)
                        request.httpMethod = "POST"
                        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
                        
                        do {
                            let dateOnlyString = date_of_birth.formatted(.iso8601.year().month().day())
                            let json = try JSONEncoder().encode(["email": email_address.lowercased(), "password": password, "dob": dateOnlyString])
                            request.httpBody = json
                        } catch {
                            error_message = "An error occurred during registration."
                            return
                        }
                        
                        URLSession.shared.dataTask(with: request) { data, response, error in
                            if let error {
                                print(error)
                                return
                            }
                            
                            if let httpResponse = response as? HTTPURLResponse {
                                if httpResponse.statusCode == 200 {
                                    authService.loginUser(email_address: email_address, password: password) { success in
                                        if success {
                                            //temp until profile page is there
                                            ProfileFetch().createProfile()
                                            
                                            isAuthenticated = true
                                        } else {
                                            error_message = authService.errorMessage ?? "Cannot authenticate user"
                                        }
                                    }
                                } else {
                                    error_message = "Error: \(httpResponse.statusCode)"
                                }
                            }
                        }.resume()

                    }) {
                        Text("Sign Up")
                            .frame(width: 162, height: 13)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(25)
                            .fontWeight(.semibold)
                            .font(.title3)
                    }
                    .padding(.bottom, 46)
                    
                }
            }
            .navigationDestination(isPresented: $isAuthenticated) {
                HomePage()
            }
        }
    }
    
    func checkEmail(email: String) -> Bool {
        return email.contains("@") && !email.isEmpty
    }
    
    func checkAge(date: Date) -> Bool {
        let dateInPast = Calendar.current.date(byAdding: .year, value: -14, to: Date())!
        return date <= dateInPast
    }
}

#Preview {
    RegistrationView()
}
