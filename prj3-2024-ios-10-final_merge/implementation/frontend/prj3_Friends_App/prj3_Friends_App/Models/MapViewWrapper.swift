//
//  MapViewWrapper.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//

import SwiftUI

struct MapViewWrapper: UIViewControllerRepresentable {
    var profile: ProfileModel
    @Binding var selectedGroupId: Int?
    
    func makeUIViewController(context: Context) -> MapViewController {
        let mapVC = MapViewController()
        mapVC.viewModel = MapViewModel(profile: profile)
        mapVC.onGroupSelected = { selectedId in
            selectedGroupId = selectedId
            print("changed")
               }
        return mapVC
    }

    func updateUIViewController(_ uiViewController: MapViewController, context: Context) {
        // Update the MapViewController's viewModel if the profile changes
        uiViewController.viewModel = MapViewModel(profile: profile)
    }
}

