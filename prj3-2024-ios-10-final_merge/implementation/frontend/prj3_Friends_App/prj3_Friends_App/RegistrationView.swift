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
            PaperBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    EpisodeHeader(
                        episode: "Pilot",
                        title: "The one where you join.",
                        subtitle: "You need to be 14 or older."
                    )
                    .padding(.bottom, 12)

                    UnderlineField(label: "Email address", text: $email_address, contentType: .emailAddress)
                        .keyboardType(.emailAddress)
                    UnderlineField(label: "Password", text: $password, isSecure: true, contentType: .newPassword)
                    UnderlineField(label: "Confirm password", text: $confirm_password, isSecure: true, contentType: .newPassword)

                    DatePicker("Date of birth", selection: $date_of_birth, in: ...Date(), displayedComponents: [.date])
                        .font(Theme.body)
                        .foregroundStyle(Theme.ink)
                        .padding(.vertical, 6)
                        .overlay(alignment: .bottom) { Rectangle().fill(Theme.line).frame(height: 1) }

                    if !error_message.isEmpty {
                        FormError(message: error_message)
                    }

                    Button(isLoading ? "Creating account…" : "Create account", action: signUp)
                        .buttonStyle(InkButtonStyle())
                        .disabled(isLoading)
                }
                .padding(28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .tint(Theme.ink)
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
