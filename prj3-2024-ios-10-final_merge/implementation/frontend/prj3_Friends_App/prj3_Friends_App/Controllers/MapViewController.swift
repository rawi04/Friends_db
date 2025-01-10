//
//  MapViewController.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//


import UIKit
import MapKit

class MapViewController: UIViewController, MKMapViewDelegate {
    var mapView: MKMapView!
    var viewModel: MapViewModel!
    private var currentInfoView: GroupInfoView?
    
    var onGroupSelected: ((Int) -> Void)?

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Initialize and configure the map
        setupMapView()
        loadMapData()
        print("loaded")

        // Add tap gesture to dismiss the info view if tapping outside
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleMapTap(_:)))
        mapView.addGestureRecognizer(tapGesture)
    }

    private func setupMapView() {
        // Set up the mapView
        mapView = MKMapView(frame: view.bounds)
        mapView.delegate = self
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(mapView)
    }

    private func loadMapData() {
        // Load the group annotations
        let annotations = self.viewModel.getGroupAnnotations()
        self.mapView.addAnnotations(annotations)
        print("Annotations to be added: \(annotations)")
        
        LocationManager().requestLocationAuthorization()
                LocationManager().startUpdatingLocation { location in
                    if let location = location {
                        let region = MKCoordinateRegion(
                            center: location.coordinate,
                            latitudinalMeters: 10000,
                            longitudinalMeters: 10000
                        )
                        self.mapView.setRegion(region, animated: true)
                    } else {
                        print("error in getting location.")
                    }
                }
    }

    // MKMapViewDelegate Methods
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is GroupAnnotation else { return nil }

        let identifier = "Group"

        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)

        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true

            let btn = UIButton(type: .custom)
            btn.setImage(UIImage(systemName: "person.2.circle.fill"), for: .normal)
            btn.tintColor = .systemGray
            btn.contentVerticalAlignment = .fill
            btn.contentHorizontalAlignment = .fill
            btn.imageView?.contentMode = .scaleAspectFit
            btn.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
            annotationView?.rightCalloutAccessoryView = btn
            
        } else {
            annotationView?.annotation = annotation
        }

        return annotationView
    }


    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control:
                 UIControl) {
        
        guard let group = view.annotation as? GroupAnnotation else { return }
        
        onGroupSelected?(group.id)
        
    }

    @objc func handleMapTap(_ gesture: UITapGestureRecognizer) {
        currentInfoView?.removeFromSuperview()
    }
}




//    private func loadMapData() {
//        // Fetch the user's location and group markers
//        viewModel.getUserCurrentLocation { [weak self] location in
//            guard let self = self, let location = location else { return }
//
//            // Set the map region based on the user's location
//            let region = MKCoordinateRegion(
//                center: location,
//                latitudinalMeters: 5000,
//                longitudinalMeters: 5000
//            )
//            self.mapView.setRegion(region, animated: true)
//
//            // Add group annotations to the map
//            let annotations = self.viewModel.getGroupAnnotations()
//            self.mapView.addAnnotations(annotations)
//        }
//    }

