//
//  GroupAnnotation.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//


import Foundation
import MapKit

class GroupAnnotation: NSObject, MKAnnotation {
    let id: Int
    let title: String?
    let coordinate: CLLocationCoordinate2D
    
    init(group: GroupModel) {
        self.id = group.id
        self.title = group.name
        self.coordinate = group.location
    }
}
