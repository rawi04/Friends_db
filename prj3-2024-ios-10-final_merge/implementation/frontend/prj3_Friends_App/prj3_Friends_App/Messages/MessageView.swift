//
//  MessageView.swift
//  prj3_Friends_App
//
//  Created by Seraphina Waider on 17.12.24.
//
import SwiftUI

struct MessageV: View {
    let message: ChatMessage
    let isCurrentUser: Bool

    var body: some View {
        HStack {
            if isCurrentUser {
                Spacer()
            }

            VStack(alignment: isCurrentUser ? .trailing : .leading) {
                Text("\(message.userId)") // Display user ID
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(message.message)
                    .padding(.horizontal, 8) // Add some horizontal padding
            }
            .padding(10)
            .background(isCurrentUser ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
            .cornerRadius(8)

            if !isCurrentUser {
                Spacer()
            }
        }
    }
}
