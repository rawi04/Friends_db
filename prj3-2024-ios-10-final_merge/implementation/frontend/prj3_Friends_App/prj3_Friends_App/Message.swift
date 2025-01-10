//
//  Message.swift
//  prj3_Friends_App
//
//  Created by Seraphina Waider on 03.12.24.
//
import UIKit

class GroupBoardViewController: UIViewController, UITableViewDataSource {

    @IBOutlet weak var tableView: UITableView!
    var messages: [Message] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        messages = loadMessages()
        tableView.reloadData()
    }

    func loadMessages() -> [Message] {
        guard let url = Bundle.main.url(forResource: "messages", withExtension: "json") else {
            print("JSON file not found.")
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let messages = try JSONDecoder().decode([Message].self, from: data)
            return messages
        } catch {
            print("Error decoding JSON: \(error)")
            return []
        }
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }


    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MessageCell", for: indexPath)
        let message = messages[indexPath.row]

        // Convert the Date to a string using a formatter
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let formattedDate = dateFormatter.string(from: message.timestamp)

        cell.textLabel?.text = "\(message.sender): \(message.message)"
        cell.detailTextLabel?.text = formattedDate

        return cell
    }
}

// MARK: - Message Model

struct Message: Codable {
    let type: Int
    let userId: Int
    let postedAt: Date
    let sender: String
    let message: String
    let timestamp: Date
}

