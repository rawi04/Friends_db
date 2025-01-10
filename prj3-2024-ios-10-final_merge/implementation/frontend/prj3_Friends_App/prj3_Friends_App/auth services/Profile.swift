//
//  Album.swift
//  prj3_Friends_App
//
//  Created by Alex on 12/3/24.
//


struct Profile: Codable, Equatable {
    let name: String
    let bio: String
    let character: String
    let hobbiesIds: [Int]
}

struct ProfileRequest: Codable {
    let userId: Int
    let name: String
    let bio: String
    let character: String
    let hobbiesIds: [Int]
}

