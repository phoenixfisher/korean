//
//  StudySessionRecord.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import Foundation
import SwiftData

@Model
final class StudySessionRecord {
    var startedAt: Date
    var completedAt: Date?
    var mode: StudyMode
    var listName: String
    var correctCount: Int
    var wrongCount: Int
    var totalCardCount: Int
    
    init(
        startedAt: Date = .now,
        completedAt: Date? = nil,
        mode: StudyMode,
        listName: String,
        correctCount: Int = 0,
        wrongCount: Int = 0,
        totalCardCount: Int = 0
    ) {
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.mode = mode
        self.listName = listName
        self.correctCount = correctCount
        self.wrongCount = wrongCount
        self.totalCardCount = totalCardCount
    }
}
