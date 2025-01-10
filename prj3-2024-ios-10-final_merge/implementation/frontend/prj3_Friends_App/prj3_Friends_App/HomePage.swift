import SwiftUI
import PhotosUI

// MARK: - HomePage
struct HomePage: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            AccountView()
                .tabItem {
                    Label("Account", systemImage: "person.circle.fill")
                }
                .tag(1)
        }
        .accentColor(.blue)
        .onAppear {
            print("HomePage has appeared")
            ProfileFetch().fetchProfile()
        }
    }
}

// MARK: - HomeView
struct HomeView: View {
    @Binding var selectedTab: Int
    @State private var selectedGroupId: Int?
    @State private var isWelcomeTextVisible: Bool = true
    @State private var profileForMap = exampleProfile
    @State private var showMap = false
    @State private var searchText = ""
    @State private var showSearchView = false
    @State private var showLoadingScreen = false
    @State private var navigateToGroup: Bool = false
    
    var body: some View {
        NavigationView {
            VStack {
                VStack {
                    HStack {
                        Text("HomePage")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .padding(.leading, 20)
                        
                        Spacer()
                        
                        Button(action: {
                            selectedTab = 1
                        }) {
                            Image(systemName: "person.crop.circle")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .padding(20)
                                .foregroundColor(.blue)
                        }
                    }
                    .background(Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5)
                    
                    Divider()
                    
                    if isWelcomeTextVisible {
                        VStack {
                            Text("Welcome back")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .padding(.top, 10)
                                .transition(.opacity)
                        }
                        .cornerRadius(14)
                    }
                    
                    HStack {
                        TextField("Search...", text: $searchText)
                            .padding(7)
                            .padding(.horizontal, 25)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            .overlay(
                                HStack {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.gray)
                                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 8)
                                    
                                    if !searchText.isEmpty {
                                        Button(action: {
                                            self.searchText = ""
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.gray)
                                                .padding(.trailing, 8)
                                        }
                                    }
                                }
                            )
                            .padding(.horizontal, 10)
                            .onTapGesture {
                                showSearchView = true
                            }
                    }
                    
                    HStack {
                        NavigationLink(destination: MapViewWrapper(profile: profileForMap, selectedGroupId: $selectedGroupId)) {
                            Image(systemName: "map")
                                .font(.headline)
                                .padding()
                                .frame(width: 40, height: 40)
                                .background(
                                    Circle()
                                        .fill(Color.gray)
                                )
                                .foregroundColor(.white)
                        }
                        
                        Button(action: {
                            print("currentgroup: \(selectedGroupId ?? -1)")
                            showLoadingScreen = true
                            GroupsViewModel().fetchGroups()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                showLoadingScreen = false
                            }
                        }) {
                            Image(systemName: "plus")
                                .font(.headline)
                                .padding()
                                .frame(width: 40, height: 40)
                                .background(
                                    Circle()
                                        .fill(Color.gray)
                                )
                                .foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                List {
                    ForEach(chatData) { chat in
                        HStack {
                            Spacer(minLength: 5)
                            
                            ChatRow(chat: chat)
                                .frame(height: 80)
                                .padding(.vertical, 5)
                                .padding(.horizontal, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.white)
                                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5)
                                )
                            
                        }
                        .onAppear {
                            withAnimation {
                                isWelcomeTextVisible = false
                            }
                        }
                    }
                    .listRowBackground(Color(.systemGroupedBackground))
                }
                .padding(.top, 20)
                .listStyle(PlainListStyle())
                .background(Color(.systemGroupedBackground))
                .navigationBarHidden(true)
            }
            .overlay(
                SwiftUI.Group {
                    if showLoadingScreen {
                        ZStack {
                            Color.black.opacity(0.4)
                                .edgesIgnoringSafeArea(.all)
                            ProgressView("Loading...")
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .foregroundColor(.white)
                                .scaleEffect(1.5)
                        }
                    }
                }
            )
        }
        .onChange(of: selectedGroupId, initial: false) { oldValue, newValue in
            if(oldValue != newValue && newValue != nil) { navigateToGroup = true }
        }
        .navigationDestination(isPresented: $navigateToGroup) {
            if let groupId = selectedGroupId {
                GroupBoardView(groupId: groupId, userId: UserDefaults.standard.integer(forKey: "userId"))
                    .onDisappear() {
                        navigateToGroup = false
                        selectedGroupId = nil
                    }
            }
        }
    }
}

// MARK: - AccountView
struct AccountView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authService: AuthService
    @StateObject var profileFetcher = ProfileFetch()
    @State private var showLogoutAlert = false
    
    @State private var bio: String = "empty variables"
    @State private var name: String = "empty variables"
    @State private var hobby: String = "(hobby)"
    @State private var character: String = "Rachel"
    
    @State private var showSettings: Bool = false
    @State private var isEditing: Bool = false
    @State private var showTest: Bool = false
    
    @State private var showImagePicker = false
    @State private var inputImage: UIImage? = nil
    @State private var profileImage: Image? = nil
    
    @State private var showActionSheet = false
    @State private var selectedUIImage: UIImage? = nil
    @State private var showSettingsAlert = false
    @State private var selectedImage: UIImage? = nil
    @State private var isAuthorized = false
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
    
    @State private var data = Date.now
    
    func loadImage() {
        guard let inputImage = inputImage else { return }
        print("Image Loaded: \(inputImage)")
        profileImage = Image(uiImage: inputImage)
    }
    
    func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            sourceType = .camera
            showImagePicker = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        self.sourceType = .camera
                        self.showImagePicker = true
                    } else {
                        self.showSettingsAlert = true
                    }
                }
            }
        case .denied, .restricted:
            showSettingsAlert = true
        @unknown default:
            break
        }
    }
    
    var body: some View {
        VStack(alignment: .center) {
            ZStack {
                Image("Wallpaperr")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .cornerRadius(50)
                
                VStack {
                    HStack {
                        Button(action: {
                            isEditing.toggle()
                            if !isEditing {
                                let updatedProfile = ProfileRequest(
                                    userId: UserDefaults.standard.integer(forKey: "userId"),
                                    name: name,
                                    bio: bio,
                                    character: character,
                                    hobbiesIds: profileFetcher.profile.hobbiesIds
                                )
                                profileFetcher.updateProfile(updatedProfile: updatedProfile)
                            }
                        }) {
                            Text(isEditing ? "Done" : "Edit")
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.blue)
                                .cornerRadius(5)
                        }
                        .padding(.leading, 80)
                        
                        Spacer()
                        ZStack(alignment: .topTrailing) {
                            Button(action: {
                                showSettings.toggle()
                            }) {
                                Image(systemName: "gear")
                                    .font(.title)
                                    .foregroundColor(.blue)
                                    .padding()
                            }
                            .sheet(isPresented: $showSettings) {
                                SettingsView()
                                
                            }
                            .padding([.trailing], 60)
                        }
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                HStack (alignment: .center){
                    ZStack {
                        if let selectedImage = selectedImage {
                            Image(uiImage: selectedImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.white, lineWidth: 4))
                                .shadow(radius: 10)
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.white, lineWidth: 4))
                                .shadow(radius: 10)
                        }
                        Button(action: {
                            showActionSheet = true
                        }) {
                            Image(systemName: "camera.fill")
                                .foregroundColor(.blue)
                                .padding(8)
                                .background(Color.white)
                                .clipShape(Circle())
                                .padding(.top, 100)
                                .padding(.leading, 100)
                        }
                        .confirmationDialog("Choose Image Source", isPresented: $showActionSheet) {
                            Button("Camera") {
                                checkCameraPermission()
                                
                            }
                            
                            Button("Photo Library") {
                                sourceType = .photoLibrary
                                showImagePicker = true
                            }
                            Button("Cancel", role: .cancel) {}
                        }
                        .sheet(isPresented: $showImagePicker) {
                            ImagePicker(selectedImage: $selectedImage, sourceType: sourceType)
                        }
                    }
                }
            }
            .frame(height: 300)
            
            VStack(alignment: .leading) {
                ScrollView {
                    HStack(){
                        Text("Profile Settings")
                            .fontWeight(.bold)
                            .fontWidth(.standard)
                            .font(.title)
                            .padding(.bottom, 10)
                            .frame(alignment: .leading)
                        Spacer()
                    }
                    .overlay(
                        Rectangle()
                            .frame(height: 0.5)
                            .foregroundColor(.gray)
                            .padding(.top, 7),
                        alignment: .bottom
                    )
                    .padding(.bottom, 15)
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                            .frame(height: isEditing ? 55 : 45)
                        
                        HStack {
                            Text("Name")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 15)
                            Spacer()
                            if isEditing {
                                TextField("Name", text: $name)
                                    .font(.body)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .frame(width: .infinity)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.trailing, 15)
                            } else {
                                Text(name)
                                    .font(.body)
                                    .padding(.trailing, 15)
                            }
                        }
                    }
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                            .frame(height: isEditing ? 55 : 45)
                        HStack {
                            Text("Character")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 15)
                            Spacer()
                            if isEditing {
                                Picker("Select Character Option", selection: $character) {
                                    Text("Rachel").tag("Rachel")
                                    Text("Monica").tag("Monica")
                                    Text("Phoebe").tag("Phoebe")
                                    Text("Chandler").tag("Chandler")
                                    Text("Joey").tag("Joey")
                                    Text("Ross").tag("Ross")
                                }
                                .pickerStyle(MenuPickerStyle())
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.trailing)
                                .accentColor(.gray)
                            } else {
                                Text(character)
                                    .font(.body)
                                    .padding(.trailing, 15)
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Bio")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 15)
                            .padding(.horizontal, 15)
                        if isEditing {
                            TextEditor(text: $bio)
                                .font(.body)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity, minHeight: 60, alignment: .topLeading)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                                .padding(.horizontal, 15)
                                .padding(.bottom, 15)
                        } else {
                            Text(bio)
                                .font(.body)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity, minHeight: 60, alignment: .topLeading)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                                .padding(.horizontal, 15)
                                .padding(.bottom, 15)
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                }
                
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        .frame(height: 60)
                    HStack {
                        Text("Retake Personality Test")
                            .font(.headline)
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {
                            showTest.toggle()
                        }) {
                            Text("Start")
                                .foregroundColor(.white)
                                .padding(5.5)
                                .background(Color.blue)
                                .cornerRadius(5)
                        }
                        .sheet(isPresented: $showTest) {
                            PersonalityTestView(profileFetcher: profileFetcher)
                        }
                    }
                    .padding(15)
                }
            }
            .padding()
            
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            profileFetcher.authService = authService
            profileFetcher.fetchProfile()
            
            name = profileFetcher.profile.name
            bio = profileFetcher.profile.bio
            character = profileFetcher.profile.character
        }
        .onChange(of: profileFetcher.profile, initial: false) { oldProfile, newProfile in
            name = newProfile.name
            bio = newProfile.bio
            character = newProfile.character
        }
        .onChange(of: authService.isLoggedIn, initial: false) { oldValue, newValue in
            if newValue == false {
                showLogoutAlert = true
            }
        }
        .alert(isPresented: $showLogoutAlert) {
            Alert(
                title: Text("Your session expired"),
                message: Text("You will need to log in again to continue."),
                primaryButton: .default(Text("Okay"), action: {
                    authService.logout()
                    dismiss()
                }),
                secondaryButton: .cancel()
            )
        }
    }
}

// MARK: - ChatRow
struct ChatRow: View {
    @State var chat: Chat
    
    var body: some View {
        NavigationLink(destination: GroupBoardView(groupId: 0, userId: 1)) {
            HStack {
                Image("Groupchat_Icon")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                
                VStack(alignment: .leading) {
                    Text(chat.name)
                        .font(.headline)
                    Text(chat.lastMessage)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text(chat.time)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 8)
        }
    }
}

// MARK: - SettingsView
struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Settings")
                .font(.largeTitle)
                .padding()
            Button(action: {
            }) {
                Text("Change Email")
                    .buttonStyle(.plain)
            }
            
            Button(action: {
            }) {
                Text("Change Password")
                    .buttonStyle(.plain)
            }
            
            Button(action: {
            }) {
                Text("Change Date of Birth")
                    .buttonStyle(.plain)
            }
            
            Button(action: {
                authService.logout()
            }) {
                Text("Logout")
                    .buttonStyle(.plain)
                
            }
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - PersonalityTestView
struct PersonalityTestView: View {
    @StateObject private var viewModel = QuizViewModel()
    @ObservedObject var profileFetcher: ProfileFetch
    
    var body: some View {
        NavigationView {
            VStack {
                if let result = viewModel.result {
                    ResultView(result: result)
                        .onAppear() {
                            let updatedProfile = ProfileRequest(
                                userId: UserDefaults.standard.integer(forKey: "userId"),
                                name: profileFetcher.profile.name,
                                bio: profileFetcher.profile.bio,
                                character: result,
                                hobbiesIds: profileFetcher.profile.hobbiesIds
                            )
                            profileFetcher.updateProfile(updatedProfile: updatedProfile)
                        }
                } else {
                    QuestionView(viewModel: viewModel)
                }
            }
            .navigationTitle("Friends Quiz")
            .padding()
        }
    }
}

// MARK: - Chat Model
struct Chat: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    let lastMessage: String
    let time: String
}

let chatData = [
    Chat(name: "The One Where Everybody Finds Out", imageName: "group1", lastMessage: "Hey! What's up?", time: "12:34 PM"),
    Chat(name: "The One with the Embryos", imageName: "group2", lastMessage: "Meeting at 3 PM?", time: "10:15 AM"),
    Chat(name: "The One with All the Resolutions", imageName: "group3", lastMessage: "Don't forget to bring snacks!", time: "Yesterday")
]

let exampleProfile = ProfileModel(
    userId: 123,
    profileId: 456,
    name: "Jane Doe",
    bio: "Lover of books and adventures.",
    character: "Ross",
    hobbiesIds: [101, 102, 103],
    groups: exampleGroups
)

let exampleGroups = [
    GroupModel(id: 1, name: "Cultural Enthusiasts", latitude: 51.370374, longitude: 6.172403),
    GroupModel(id: 2, name: "Tech Meetup", latitude: 51.371715, longitude: 6.168426),
    GroupModel(id: 3, name: "Hiking Adventures", latitude: 51.374208, longitude: 6.163885)
]

// MARK: - HomePage_Previews
struct HomePage_Previews: PreviewProvider {
    static var previews: some View {
        HomePage()
    }
}

// MARK: - GroupBoardView
struct GroupBoardView: View {
    let groupId: Int
    let userId: Int
    
    @State private var group: GroupWithMessages?
    @State private var isLoading = true
    @State private var newMessageText: String = ""
    
    var body: some View {
        NavigationView {
            VStack {
                if isLoading {
                    ProgressView("Loading group...")
                        .progressViewStyle(.circular)
                        .scaleEffect(1.5)
                } else if let group = group {
                    VStack {
                        Text(group.name)
                            .font(.title)
                            .padding()
                        
                        ScrollViewReader { proxy in
                            ScrollView {
                                ForEach(group.messages) { message in
                                    MessageView(message: message, isCurrentUser: message.userId == userId)
                                        .id(message.id)
                                }
                            }
                            .onAppear {
                                if let lastMessage = group.messages.last {
                                    proxy.scrollTo(lastMessage.id)
                                }
                            }
                            .onChange(of: group.messages.count) { _ in
                                if let lastMessage = group.messages.last {
                                    proxy.scrollTo(lastMessage.id)
                                }
                            }
                        }
                        
                        HStack {
                            TextField("Enter message", text: $newMessageText)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            Button(action: sendMessage) {
                                Text("Send")
                            }
                        }
                        .padding()
                    }
                } else {
                    Text("Failed to load group.")
                }
            }
            .navigationTitle("Group Chat")
        }
        .onAppear {
            fetchGroupData(groupId: groupId)
        }
    }
    
    private func fetchGroupData(groupId: Int) {
           guard let url = URL(string: "http://127.0.0.1:3000/ping\(groupId)/chat") else { return }
           
           URLSession.shared.dataTask(with: url) { data, response, error in
               guard let data = data else {
                   print("No data in response: \(String(describing: error))")
                   
                   // Example response
                   let exampleMessages: [Message] = [
                       Message(id: 1, userId: 101, message: "Hey everyone!", timestamp: "10:30 AM", userName: "Jane Doe", userProfilePicture: "person.circle.fill"),
                       Message(id: 2, userId: 102, message: "Hi there!", timestamp: "10:32 AM", userName: "Jane Doe2", userProfilePicture: "person.circle.fill"),
                       Message(id: 3, userId: 101, message: "Are we still on for the meetup later?", timestamp: "10:35 AM", userName: "Jane Doe", userProfilePicture: "person.circle.fill"),
                       Message(id: 4, userId: 103, message: "Yep! I'll be there.", timestamp: "10:38 AM", userName: "Jane Doe3", userProfilePicture: "person.circle.fill"),
                       Message(id: 5, userId: 102, message: "Great, see you all soon!", timestamp: "10:40 AM", userName: "Peter Pan", userProfilePicture: "person.circle.fill"),
                        Message(id: 6, userId: 101, message: "Awesome, can't wait!", timestamp: "10:42 AM", userName: "Jane Doe", userProfilePicture: "person.circle.fill"),
                        Message(id: 7, userId: 102, message: "What time are we meeting?", timestamp: "10:43 AM", userName: "Jane Doe2", userProfilePicture: "person.circle.fill"),
                        Message(id: 8, userId: 103, message: "It is at 7 pm", timestamp: "10:44 AM", userName: "Jane Doe3", userProfilePicture: "person.circle.fill")
                   ]
                   let exampleGroupData = GroupWithMessages(groupId: 1, name: "Example Group", messages: exampleMessages)
                   DispatchQueue.main.async {
                       self.group = exampleGroupData
                       self.isLoading = false
                   }
                   return
               }
               
               do {
                   let decoder = JSONDecoder()
                   let groupData = try decoder.decode(GroupWithMessages.self, from: data)
                   DispatchQueue.main.async {
                       self.group = groupData
                       self.isLoading = false
                   }
                   print("fetchGroupData \(groupData)")
               } catch {
                   print("Failed to decode JSON: \(error)")
                   // Example response
                    let exampleMessages: [Message] = [
                         Message(id: 1, userId: 101, message: "Hey everyone!", timestamp: "10:30 AM", userName: "Jane Doe", userProfilePicture: "person.circle.fill"),
                         Message(id: 2, userId: 102, message: "Hi there!", timestamp: "10:32 AM", userName: "Jane Doe2", userProfilePicture: "person.circle.fill"),
                         Message(id: 3, userId: 101, message: "Are we still on for the meetup later?", timestamp: "10:35 AM", userName: "Jane Doe", userProfilePicture: "person.circle.fill"),
                         Message(id: 4, userId: 103, message: "Yep! I'll be there.", timestamp: "10:38 AM", userName: "Jane Doe3", userProfilePicture: "person.circle.fill"),
                         Message(id: 5, userId: 102, message: "Great, see you all soon!", timestamp: "10:40 AM", userName: "Jane Doe2", userProfilePicture: "person.circle.fill"),
                          Message(id: 6, userId: 101, message: "Awesome, can't wait!", timestamp: "10:42 AM", userName: "Jane Doe", userProfilePicture: "person.circle.fill"),
                          Message(id: 7, userId: 102, message: "What time are we meeting?", timestamp: "10:43 AM", userName: "Jane Doe2", userProfilePicture: "person.circle.fill"),
                          Message(id: 8, userId: 103, message: "It is at 7 pm", timestamp: "10:44 AM", userName: "Jane Doe3", userProfilePicture: "person.circle.fill")
                    ]
                   let exampleGroupData = GroupWithMessages(groupId: 1, name: "Example Group", messages: exampleMessages)
                   DispatchQueue.main.async {
                       self.group = exampleGroupData
                       self.isLoading = false
                   }
               }
           }.resume()
       }
    
    private func sendMessage() {
        guard let url = URL(string: "http://127.0.0.1:3000/ping\(groupId)/send") else { return }
        
        // Get current timestamp
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "h:mm a" // Format: 10:30 AM
        let timestamp = dateFormatter.string(from: Date())
        
        // Get the name and profile from the user id for example purposes
        var userName = "Unknown User"
        var profilePicture = "person.circle.fill"
        
        switch userId {
        case 1:
            userName = "Jane Doe"
            profilePicture = "person.circle.fill"
        case 2:
            userName = "Peter Pan"
            profilePicture = "person.circle.fill"
        case 3:
            userName = "Alice Wonderland"
            profilePicture = "person.circle.fill"
        default:
            break
        }
        
        let messageData = SendMessage(userId: userId, message: newMessageText, timestamp: timestamp, userName: userName, userProfilePicture: profilePicture)
        
        guard let httpBody = try? JSONEncoder().encode(messageData) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error sending message: \(error)")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                print("Invalid response sending Message")
                return
            }
            
            DispatchQueue.main.async {
                self.newMessageText = ""
                fetchGroupData(groupId: groupId)
                print("Message send")
            }
        }.resume()
    }
}

// MARK: - MessageView
struct MessageView: View {
    let message: Message
    let isCurrentUser: Bool
    
    var body: some View {
         HStack(alignment: .bottom) {
             if isCurrentUser {
                 Spacer()
                 VStack(alignment: .trailing) {
                     Text(message.message)
                         .padding(10)
                         .background(Color.blue)
                         .foregroundColor(.white)
                         .cornerRadius(10)
                     Text(message.timestamp)
                         .font(.caption)
                         .foregroundColor(.gray)
                 }
                 
             } else {
                 HStack(alignment: .top){
                     Image(systemName: message.userProfilePicture)
                         .resizable()
                         .frame(width: 20, height: 20)
                         .clipShape(Circle())
                     
                     VStack(alignment: .leading){
                        Text(message.userName)
                             .font(.caption)
                             .foregroundColor(.gray)
                        
                         Text(message.message)
                             .padding(10)
                             .background(Color.gray.opacity(0.2))
                             .cornerRadius(10)
                     }
                     
                     
                 }
                 Spacer()
             }
         }
         .padding(.vertical, 5)
         .padding(.horizontal)
     }
}

// MARK: - Message, GroupWithMessages, SendMessage Models
struct SendMessage: Codable {           // Defines a structure to represent data for sending a message
    var userId: Int                     // Stores the ID of the user sending the message (as a whole number)
    var message: String                 // Stores the text content of the message
    var timestamp: String               // Stores the date and time the message was sent (as text)
    var userName: String                // Stores the name of the user sending the message
    var userProfilePicture: String      // Stores the address of the user's profile picture
}

struct GroupWithMessages: Codable, Identifiable {       // Defines a structure for a group and its messages
    var id: Int { groupId }                             // An ID for the group (same as groupId for now)
    let groupId: Int                                    // A unique ID of the message group (whole number that cannot be changed)
    let name: String                                    // Name of the message group (text)
    let messages: [Message]                             // List of individual messages in this group
}


struct Message: Codable, Identifiable {     // Defines a structure for an individual message
    let id: Int                             // A unique ID of the message (whole number that cannot be changed)
    let userId: Int                         // The ID of the user who sent this message (whole number that cannot be changed)
    let message: String                     // The text content of the message (cannot be changed)
    let timestamp: String                   // The date and time the message was sent (text, cannot be changed)
    let userName: String                    // The name of the user who sent the message (text, cannot be changed)
    let userProfilePicture: String          // The address of the user's profile picture (text, cannot be changed)
}
