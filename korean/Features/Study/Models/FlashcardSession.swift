//
//  FlashcardSession.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

struct FlashcardSession {
    enum Answer {
        case correct
        case wrong
    }

    let listName: String
    private(set) var cards: [DictionaryEntrySummary]

    private(set) var isAnswerShowing = false
    private var answers: [Answer] = []

    var currentIndex: Int { answers.count }

    var currentCard: DictionaryEntrySummary? {
        guard cards.indices.contains(currentIndex) else { return nil }
        return cards[currentIndex]
    }

    var correctCount: Int { answers.filter { $0 == .correct }.count }
    var wrongCount: Int { answers.filter { $0 == .wrong }.count }

    var canUndo: Bool { !answers.isEmpty }
    var isComplete: Bool { currentIndex >= cards.count }
    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }
    
    var nextCard: DictionaryEntrySummary? {
        let nextIndex = currentIndex + 1
        guard cards.indices.contains(nextIndex) else { return nil }
        return cards[nextIndex]
    }
    
    // Mutating functions
    mutating func toggleAnswer() { isAnswerShowing.toggle() }
    mutating func answer(_ answer: Answer) {
        guard !isComplete else { return }
        answers.append(answer)
        isAnswerShowing = false
    }

    mutating func undo() {
        guard answers.popLast() != nil else { return }
        isAnswerShowing = false
    }

    mutating func reshuffleRemaining() {
        guard currentIndex < cards.count else { return }
        cards.replaceSubrange(currentIndex..., with: cards[currentIndex...].shuffled())
    }
}
