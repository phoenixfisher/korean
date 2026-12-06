//
//  StudyReviewRecord.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import Foundation
import SwiftData

enum StudyDirection: String, Codable {
    case koreanToMeaning
    case meaningToKorean
}

@Model
final class StudyReviewRecord {
    var entryID: Int64
    var reviewedAt: Date
    var wasCorrect: Bool
    var mode: StudyMode
    var direction: StudyDirection
    var responseTime: TimeInterval?

    init(
        entryID: Int64,
        reviewedAt: Date = .now,
        wasCorrect: Bool,
        mode: StudyMode,
        direction: StudyDirection,
        responseTime: TimeInterval? = nil
    ) {
        self.entryID = entryID
        self.reviewedAt = reviewedAt
        self.wasCorrect = wasCorrect
        self.mode = mode
        self.direction = direction
        self.responseTime = responseTime
    }
}
