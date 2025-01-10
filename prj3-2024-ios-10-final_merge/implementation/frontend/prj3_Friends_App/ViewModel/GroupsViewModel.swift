import SwiftUI

final class GroupsViewModel {
    @Published var groups: [Group] = []
    @Published var isLoading: Bool = false

    func fetchGroups() {
        guard let userId = UserDefaults.standard.string(forKey: "userId") else {
            print("Error: userId not found in UserDefaults")
            return
        }

        //default location
        var latitude = 51.5074
        var longitude = 1.2
        
        LocationManager().requestLocationAuthorization()
                LocationManager().startUpdatingLocation { location in
                    if let location = location {
                        latitude = location.coordinate.latitude
                        longitude = location.coordinate.longitude
                    } else {
                        print("error in getting location.")
                    }
                }

        isLoading = true
        APIClientFindGroup.shared.fetchGroups(userId: userId, latitude: latitude, longitude: longitude) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success():
                    print("success")
                case .failure(let error):
                    print("Error fetching groups: \(error.localizedDescription)")
                }
            }
        }
    }
}
