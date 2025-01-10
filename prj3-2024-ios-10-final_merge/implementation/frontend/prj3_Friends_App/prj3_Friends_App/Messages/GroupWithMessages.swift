//
//  GroupWithMessages.swift
//  prj3_Friends_App
//
//  Created by Seraphina Waider on 17.12.24.
//

import Foundation

struct GroupWithM: Identifiable {
    let id: Int
    let name: String
    let messages: [ChatMessage]
}
