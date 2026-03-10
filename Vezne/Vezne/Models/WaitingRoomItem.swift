//
//  WaitingRoomItem.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 19.02.2026.
//

import Foundation

/// A deferred purchase candidate kept in the waiting room.
struct WaitingRoomItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var priceTRY: Double
    var createdAt: Date

    init(id: UUID = UUID(), name: String, priceTRY: Double, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.priceTRY = priceTRY
        self.createdAt = createdAt
    }
}
