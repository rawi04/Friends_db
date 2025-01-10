//
//  LocationManager.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//


import Foundation
import CoreLocation

// LocationManager Class responsible for handling location authorization and location updates
class LocationManager: NSObject, CLLocationManagerDelegate {
    
    private let locationManager = CLLocationManager()
    private var locationUpdateHandler: ((CLLocation?) -> Void)?
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }

    // Request location authorization
    func requestLocationAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }

    // Start location updates
    func startUpdatingLocation(completion: @escaping (CLLocation?) -> Void) {
        locationUpdateHandler = completion
        requestLocationAuthorization()
        
        if CLLocationManager.locationServicesEnabled() {
            locationManager.startUpdatingLocation()
        } else {
            completion(nil) // If location services are disabled, return nil
        }
    }

    // Stop location updates
    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }
    
    // Handle location updates
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.first {
            locationUpdateHandler?(location)
        }
    }
    
    // Handle authorization status changes
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()
        }
    }
    
    // Handle location manager errors
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location Manager failed with error: \(error)")
        locationUpdateHandler?(nil) // Return nil if there's an error
    }
}
