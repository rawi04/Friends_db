import Foundation
import SwiftUI

class AuthService: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var errorMessage: String? = nil
    @Published var jwtToken: String? = nil
    @Published var userId: Int? = nil
    
    @Published var isLoggedIn: Bool = false
    
    func initialise() {
        if (UserDefaults.standard.integer(forKey: "userId") != nil &&
           UserDefaults.standard.string(forKey: "jwtToken") != nil) {
                self.isLoggedIn = true
        } else { self.isLoggedIn = false; }
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: "userId")
        UserDefaults.standard.removeObject(forKey: "jwtToken")
        self.isLoggedIn = false
    }

    
    func loginUser(email_address: String, password: String, completion: @escaping (Bool) -> Void) {
        
        guard !email_address.isEmpty else {
            DispatchQueue.main.async {
                self.errorMessage = "Email field is empty."
            }
            completion(false)
            return
        }
        
        guard !password.isEmpty else {
            DispatchQueue.main.async {
                self.errorMessage = "Password field is empty."
            }
            completion(false)
            return
        }
        
        DispatchQueue.main.async {
            self.errorMessage = nil
        }
        
        guard let url = URL(string: Constants.server + "/login") else {
            self.errorMessage = "Error with url."
            completion(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
        let body: [String: String] = ["email": email_address, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to retrieve data: \(error.localizedDescription)"
                }
                completion(false)
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.errorMessage = "Invalid response from server."
                }
                completion(false)
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let token = json["token"] as? String,
                              let userId = json["userId"] as? Int {
                               
                               DispatchQueue.main.async {
                                   self.jwtToken = token
                                   self.userId = userId
                                   self.isAuthenticated = true
                                   
                                   UserDefaults.standard.set(token, forKey: "jwtToken")
                                   UserDefaults.standard.set(userId, forKey: "userId")
                                   
                                   print("userId: \(userId)")
                                   completion(true)
                               }
                } else {
                    DispatchQueue.main.async {
                        self.errorMessage = "User not found. Please check your credentials."
                    }
                    completion(false)
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "JSON decoding error: \(error.localizedDescription)"
                }
                print(error.localizedDescription)
                completion(false)
            }
            
        }.resume()
    }
}
