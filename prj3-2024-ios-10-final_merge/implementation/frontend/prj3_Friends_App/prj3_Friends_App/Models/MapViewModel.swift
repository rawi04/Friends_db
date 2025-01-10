//
//  MapViewModel.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//


import Foundation
import CoreLocation
import MapKit

class MapViewModel: ObservableObject {
    @Published var selectedGroupId: Int?
    
    private let locationManager = LocationManager() // Use the separate LocationManager class
    var profile: ProfileModel
    var userLocationHandler: ((CLLocationCoordinate2D?) -> Void)?
    
    init(profile: ProfileModel) {
        self.profile = profile
    }

    // Request user current location
    func getUserCurrentLocation(completion: @escaping (CLLocationCoordinate2D?) -> Void) {
        userLocationHandler = completion
        
        // Start location updates through LocationManager
        locationManager.startUpdatingLocation { [weak self] location in
            guard let self = self else { return }
            
            if let location = location {
                // Return the user's coordinate
                self.userLocationHandler?(location.coordinate)
            } else {
                self.userLocationHandler?(nil) // In case of error
            }
        }
    }
    
    // Generate group annotations for the map
    func getGroupAnnotations() -> [GroupAnnotation] {
        var annotations: [GroupAnnotation] = []

        // Loop through each group and create an annotation for it
        for group in profile.groups {
            let annotation = GroupAnnotation(group: group)
            annotations.append(annotation)
        }

        return annotations
    }
}
