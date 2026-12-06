//
//  EntryRecord.swift
//  korean
//
//  Created by Phoenix Fisher on 12/2/26.
//

import SwiftData
import Foundation

enum EntryKind: String, Codable {
    case hanja
    case word
}

@Model
final class EntryRecord {
    @Attribute(.unique) var entryID: Int64
    
    var kind: EntryKind
    var summary: DictionaryEntrySummary
    
    var favoritedAt: Date?
    var lastViewedAt: Date?
    
    init(
        kind: EntryKind,
        summary: DictionaryEntrySummary
    ) {
        self.entryID = summary.id
        self.kind = kind
        self.summary = summary
        self.favoritedAt = nil
        self.lastViewedAt = nil
    }
}

@Model
final class UserList {
    @Attribute(.unique) var id: UUID
    
    var name: String
    var items: [DictionaryEntrySummary]
    
    var addedAt: Date
    var sortOrder: Int
    
    init(
        id: UUID = UUID(),
        name: String,
        items: [DictionaryEntrySummary] = [],
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.addedAt = Date()
        self.sortOrder = sortOrder
    }
    
    func add(_ entries: [DictionaryEntrySummary]) {
        var updatedItems = items
        let existingIDs = Set(updatedItems.map(\.id))
        
        updatedItems.append(
            contentsOf: entries.filter {
                !existingIDs.contains($0.id)
            }
        )
        
        items = updatedItems
    }
}
