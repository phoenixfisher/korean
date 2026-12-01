//
//  Favorite.swift
//  korean
//
//  Created by Phoenix Fisher on 12/2/26.
//

import Foundation
import SwiftData

@Model
final class Favorite {
    @Attribute(.unique) var entryID: Int64
    var lemma: String
    var englishLemma: String
    var addedAt: Date
    
    init(summary: DictionaryEntrySummary) {
        entryID = summary.id
        lemma = summary.lemma
        englishLemma = summary.englishLemma ?? ""
        addedAt = .now
    }
}
