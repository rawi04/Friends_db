//
//  GroupInfoView.swift
//  prj3_Friends_App
//
//  Created by Lauran Schutjens on 08/12/2024.
//

import UIKit

class GroupInfoView: UIView {

    var group: GroupAnnotation

    // UI elements to display group info
    private var nameLabel: UILabel!
    private var idLabel: UILabel!
    
    // Initialize with the group data
    init(frame: CGRect, group: GroupAnnotation) {
        self.group = group
        super.init(frame: frame)
        setupView()
        updateView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        // Set the background color and rounded corners
        self.backgroundColor = .white
        self.layer.cornerRadius = 10
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 0, height: 1)
        self.layer.shadowOpacity = 0.2
        self.layer.shadowRadius = 4
        
        // Set up the labels
        nameLabel = UILabel()
        nameLabel.font = UIFont.boldSystemFont(ofSize: 14)
        self.addSubview(nameLabel)

        idLabel = UILabel()
        idLabel.font = UIFont.systemFont(ofSize: 12)
        self.addSubview(idLabel)
        
        // Apply auto layout constraints
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        idLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: self.topAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 10),
            nameLabel.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -10),
            
            idLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 10),
            idLabel.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 10),
            idLabel.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -10),
            idLabel.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -10)
        ])
    }
    
    private func updateView() {
        // Update the UI elements with the group's data
        nameLabel.text = "Group: \(group.title ?? "Unknown")"
        idLabel.text = "ID: \(group.id)"
    }
}

