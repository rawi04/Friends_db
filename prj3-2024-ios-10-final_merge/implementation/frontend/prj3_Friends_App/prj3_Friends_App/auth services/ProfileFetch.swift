//
//  AlbumViewModel.swift
//  prj3_Friends_App
//
//  Created by Alex on 12/3/24.
//


import Foundation

class ProfileFetch: ObservableObject {
    @Published var profile: Profile = Profile(name: "", bio: "", character: "", hobbiesIds: [])
    var authService: AuthService?
    
    func updateProfile(updatedProfile: ProfileRequest) {
        guard let userId = UserDefaults.standard.value(forKey: "userId") as? Int else {
            print("User ID not found")
            return
        }
        
        guard let token = UserDefaults.standard.string(forKey: "jwtToken") else {
            print("JWT Token not found")
            return
        }
        
        let url = URL(string: Constants.server + "/profiles/\(userId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(token, forHTTPHeaderField: "Authorization")
        
        do {
            let jsonData = try JSONEncoder().encode(updatedProfile)
            request.httpBody = jsonData
        } catch let encodingError {
            print("Failed to encode profile data:", encodingError)
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error while updating profile:", error)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid response")
                return
            }
            
            if httpResponse.statusCode == 200 {
                print("Profile updated successfully")
                guard let data = data else {
                    print("No data received")
                    return
                }
                
                do {
                    let decodedData = try JSONDecoder().decode(Profile.self, from: data)
                    DispatchQueue.main.async {
                        self.profile = decodedData
                    }
                } catch let jsonError {
                    print("Failed to decode JSON:", jsonError)
                }
            } else if httpResponse.statusCode == 401 {
                DispatchQueue.main.async {
                    self.authService?.isLoggedIn = false
                }
            } else {
                print("Failed to update profile, status code: \(httpResponse.statusCode)")
                
                if let data = data {
                    print("Error details:", String(data: data, encoding: .utf8) ?? "No error details")
                }
            }
        }
        
        task.resume()
    }

    
    func fetchProfile() {
        guard let userId = UserDefaults.standard.value(forKey: "userId") as? Int else {
            print("User ID not found")
            return
        }
        
        guard let token = UserDefaults.standard.string(forKey: "jwtToken") else {
            print("JWT Token not found")
            return
        }

        let url = URL(string: Constants.server + "/profiles/\(userId)")!
        
        print("gutURL: \(url)")
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
        //jwtoken
        request.setValue(token, forHTTPHeaderField: "Authorization")
        
  
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error while fetching profile data:", error)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid response")
                return
            }
            
            if httpResponse.statusCode == 401 {
                DispatchQueue.main.async {
                    self.authService?.isLoggedIn = false
                }
                return
            }
            
            if httpResponse.statusCode != 200 {
                print("Failed to fetch profile, status code: \(httpResponse.statusCode)")
                return
            }
            
            guard let data = data else {
                print("No data received")
                return
            }

            do {
                let decodedData = try JSONDecoder().decode(Profile.self, from: data)
                DispatchQueue.main.async {
                    self.profile = decodedData
                }
            } catch let jsonError {
                print("token: \(token)")
                print("user: \(userId)")
                print("json: " + String(data: data, encoding: .utf8)!)
                print("Failed to decode JSON:", jsonError)
            }
        }

        task.resume()

        
        task.resume()
    }
        
    func createProfile() {
        guard let url = URL(string: Constants.server + "/profiles") else {
            print("error 1")
            return
        }
        
        guard let userId = UserDefaults.standard.value(forKey: "userId") as? Int else {
            print("User ID not found")
            return
        }
        
        guard let token = UserDefaults.standard.string(forKey: "jwtToken") else {
            print("JWT Token not found")
            return
        }
        
        let profile = ProfileRequest(
            userId: userId,
            name: "Enter Your Name...",
            bio: "Enter Your Bio...",
            character: "Monica",
            hobbiesIds: []
        )
        
        guard let jsonData = try? JSONEncoder().encode(profile) else {
            print("error 2")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.httpBody = jsonData
        
        if let httpBody = request.httpBody {
            if let bodyString = String(data: httpBody, encoding: .utf8) {
                print("Request Body: \(bodyString)")
            }
        } else {
            print("No body in the request.")
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    print("Error while making the request: \(error.localizedDescription)")
                }
                return
            }
        
            if let httpResponse = response as? HTTPURLResponse {
                DispatchQueue.main.async {
                    print("HTTP Status Code: \(httpResponse.statusCode)")
                }
            
                if httpResponse.statusCode == 401 {
                    DispatchQueue.main.async {
                        self.authService?.isLoggedIn = false
                    }
                    return
                }
            }
        
            if let data = data {
                DispatchQueue.main.async {
                    if let responseBody = String(data: data, encoding: .utf8) {
                        print("Response Body: \(responseBody)")
                    } else {
                        print("Response Body: Unable to decode response data")
                    }
                }
            } else {
                DispatchQueue.main.async {
                    print("No data received from the server.")
                }
            }
        }.resume()

    }
}
