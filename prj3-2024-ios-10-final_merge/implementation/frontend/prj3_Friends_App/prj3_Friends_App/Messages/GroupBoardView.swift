//
//  GroupBoardView.swift
//  prj3_Friends_App
//
//  Created by Seraphina Waider on 17.12.24.
//

import SwiftUI

struct GroupBoardV: View {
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

                        ScrollViewReader { proxy in // Add ScrollViewReader
                            ScrollView {
                                ForEach(group.messages) { message in
                                    MessageView(message: message, isCurrentUser: message.userId == userId)
                                        .id(message.id) // Important: Use message.id for scrolling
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
                    Text("Failed to load group.") // Handle loading failure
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
            // ... (Error handling and decoding as before)
        }.resume()
    }

    private func sendMessage() {
        // ... (Sending message as before)
    }
}
#Preview {
    GroupBoardView(groupId: 1, userId: 1)
}
