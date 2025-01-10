//
//  ProfileModel.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//


struct ProfileModel {
    let userId: Int
    let profileId: Int
    let name: String
    let bio: String
    let character: String
    let hobbiesIds: [Int]
    var groups: [GroupModel]
    
    init(userId: Int, profileId: Int, name: String, bio: String, character: String, hobbiesIds: [Int], groups: [GroupModel]) {
        self.userId = userId
        self.profileId = profileId
        self.name = name
        self.bio = bio
        self.character = character
        self.hobbiesIds = hobbiesIds
        self.groups = groups
    }
}
