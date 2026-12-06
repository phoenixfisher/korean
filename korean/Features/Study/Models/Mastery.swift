//
//  Mastery.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import Foundation
import SwiftUI

enum MasteryLevel: String, CaseIterable, Hashable {
    case new = "New"
    case learning = "Learning"
    case familiar = "Familiar"
    case strong = "Strong"
    case mastered = "Mastered"
}

extension MasteryLevel {
    var color: Color {
        switch self {
        case .new: .gray
        case .learning: .orange
        case .familiar: .blue
        case .strong: .indigo
        case .mastered: .green
        }
    }
}

enum MasteryCalculator {
    static func level(
        for entryID: Int64,
        direction: StudyDirection,
        from reviews: [StudyReviewRecord]
    ) -> MasteryLevel {
        let history = reviews
            .filter { $0.entryID == entryID && $0.direction == direction }
            .sorted { $0.reviewedAt < $1.reviewedAt }

        guard let firstReview = history.first else { return .new }

        var longestRetainedInterval: TimeInterval = 0
        var previousReview = firstReview

        for review in history.dropFirst() {
            let interval = review.reviewedAt.timeIntervalSince(
                previousReview.reviewedAt
            )

            if review.wasCorrect {
                longestRetainedInterval = max(
                    longestRetainedInterval,
                    interval
                )
            } else {
                longestRetainedInterval = 0
            }

            previousReview = review
        }

        let days = longestRetainedInterval / 86_400

        switch days {
        case 30...:
            return .mastered
        case 7...:
            return .strong
        case 1...:
            return .familiar
        default:
            return .learning
        }
    }
}
