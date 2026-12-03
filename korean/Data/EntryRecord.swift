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
