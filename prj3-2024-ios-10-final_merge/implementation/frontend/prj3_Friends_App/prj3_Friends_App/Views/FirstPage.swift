import SwiftUI

struct FirstPageView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        NavigationStack {
            ZStack {
                Image("friendWall")
                    .resizable()
                    .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    if authService.isLoggedIn {
                        HomePage()
                    } else {
                        NavigationLink(destination: LoginPage()) {
                            Text("Log in")
                                .frame(width: 162, height: 13)
                                .padding()
                                .background(Color.white.opacity(0.77))
                                .foregroundColor(.black)
                                .cornerRadius(25)
                        }

                        NavigationLink(destination: RegistrationView()) {
                            Text("Register")
                                .frame(width: 162, height: 13)
                                .padding()
                                .background(Color.white.opacity(0.77))
                                .foregroundColor(.black)
                                .cornerRadius(25)
                        }
                    }
                }
            }
        }
    }
}
