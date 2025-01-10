//
//  APIClient.swift
//  prj3_Friends_App
//
//  Created by Alex on 12/13/24.
//


import Foundation

class APIClientFindGroup {
    static let shared = APIClientFindGroup()
    
    func fetchGroups(userId: String, latitude: Double, longitude: Double, completion: @escaping (Result<Void, Error>) -> Void) {
        let url = URL(string: Constants.server + "/search")!
        var request = URLRequest(url: url)
        guard let token = UserDefaults.standard.string(forKey: "jwtToken") else {
            print("JWT Token not found")
            return
        }

        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(token, forHTTPHeaderField: "Authorization")

        let payload: [String: Any] = [
            "userId": Int(userId)!,
            "coordinates": [
                "latitude": latitude,
                "longitude": longitude
            ] 
        ]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payload, options: [])
            print("Sent JSON: \(String(data: jsonData, encoding: .utf8) ?? "Invalid JSON")")
            request.httpBody = jsonData
        } catch {
            completion(.failure(error))
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            if let data = data {
                print("Received Data: \(String(data: data, encoding: .utf8) ?? "Invalid Data")")
            }

            do {
                completion(.success(()))
            }
        }.resume()
    }

}
