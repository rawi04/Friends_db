import SwiftUI

struct RegistrationView: View {
    @State private var isLoading = false
    @State private var email_address = ""
    @State private var password = ""
    @State private var confirm_password = ""
    @State private var error_message = ""
    @State private var date_of_birth = Date()
    @State private var isAuthenticated: Bool = false
    @StateObject private var authService = AuthService()
    
    var body: some View {
        ZStack {
            SitcomBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("S01 · E01 · PILOT")
                        .font(Theme.typewriter(13))
                        .tracking(2)
                        .foregroundStyle(Theme.yellow)
                    EpisodeTitle(words: ["The", "One", "Where", "You", "Join", "The", "Cast"])

                    SitcomField(label: "Email address", text: $email_address, contentType: .emailAddress)
                        .keyboardType(.emailAddress)
                    SitcomField(label: "Password", text: $password, isSecure: true, contentType: .newPassword)
                    SitcomField(label: "Confirm password", text: $confirm_password, isSecure: true, contentType: .newPassword)

                    DatePicker("Date of birth", selection: $date_of_birth, in: ...Date(), displayedComponents: [.date])
                        .font(.subheadline.weight(.semibold))
                        .padding(14)
                        .background(Theme.yellow)
                        .foregroundStyle(Theme.ink)
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                    if !error_message.isEmpty {
                        Label(error_message, systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.yellow)
                    }

                    Button(isLoading ? "Brewing…" : "Sign up", action: signUp)
                        .buttonStyle(SitcomButtonStyle())
                        .disabled(isLoading)
                }
                .padding(28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(Theme.yellow)
        .navigationDestination(isPresented: $isAuthenticated) {
            HomePage()
        }
    }

    private func signUp() {
        if confirm_password != password {
            error_message = "Passwords do not match"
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

        var request = URLRequest(url: URL(string: Constants.server + "/register")!)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let dateOnlyString = date_of_birth.formatted(.iso8601.year().month().day())
        request.httpBody = try? JSONEncoder().encode(["email": email_address.lowercased(), "password": password, "dob": dateOnlyString])

        isLoading = true
        URLSession.shared.dataTask(with: request) { _, response, error in
            // UI state may only change on the main thread
            DispatchQueue.main.async {
                isLoading = false
                if let error {
                    error_message = "Could not reach the server: \(error.localizedDescription)"
                    return
                }
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                    error_message = "Sign up failed (\(code))"
                    return
                }
                authService.loginUser(email_address: email_address, password: password) { success in
                    if success {
                        ProfileFetch().createProfile()
                        isAuthenticated = true
                    } else {
                        error_message = authService.errorMessage ?? "Cannot authenticate user"
                    }
                }
            }
        }.resume()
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
