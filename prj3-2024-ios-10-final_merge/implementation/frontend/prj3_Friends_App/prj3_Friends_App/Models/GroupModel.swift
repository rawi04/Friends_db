//
//  GroupModel.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//


import Foundation
import CoreLocation

class GroupModel {
    var id: Int
    var name: String
    var location: CLLocationCoordinate2D
    
    init(id: Int, name: String, latitude: Double, longitude: Double) {
        self.id = id
        self.name = name
        self.location = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
