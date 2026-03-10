//
//  WaitingRoomSavedItem.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import Foundation

/// Historical record for a cancelled waiting-room purchase.
struct WaitingRoomSavedItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var savedAmountTRY: Double
    var createdAt: Date
    var cancelledAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        savedAmountTRY: Double,
        createdAt: Date,
        cancelledAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.savedAmountTRY = savedAmountTRY
        self.createdAt = createdAt
        self.cancelledAt = cancelledAt
    }
}

