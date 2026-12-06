//
//  FlashcardSession.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

struct FlashcardSession {
    enum Answer {
        case correct
        case wrong // Don't want to confuse with incorrect later
    }
    
    let listName: String
    let cards: [DictionaryEntrySummary]
    
    private(set) var currentIndex = 0
    private(set) var isAnswerShowing = false
    private(set) var correctCount = 0
    private(set) var wrongCount = 0
    
    var currentCard: DictionaryEntrySummary? {
        guard cards.indices.contains(currentIndex) else { return nil }
        return cards[currentIndex]
    }
    
    var isComplete: Bool { currentIndex >= cards.count }
    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }
    
    mutating func toggleAnswer() { isAnswerShowing.toggle() }
    mutating func answer(_ answer: Answer) {
        switch answer {
        case .correct: correctCount += 1
        case .wrong: wrongCount += 1
        }
        
        currentIndex += 1
        isAnswerShowing = false
    }
}
