//
//  StudyMode.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

enum StudyMode: String, Codable, Identifiable, CaseIterable {
    var id: Self { self }
    
    case flashcards
    case multipleChoice
    case typing
    case hanja
    
    var displayName: String {
        switch self {
        case .flashcards: "Flashcards"
        case .multipleChoice: "Multiple Choice"
        case .typing: "Typing"
        case .hanja: "Hanja"
        }
    }
    
    var symbol: String {
        switch self {
        case .flashcards: "rectangle.on.rectangle"
        case .multipleChoice: "checklist"
        case .typing: "keyboard"
        case .hanja: "character.book.closed"
        }
    }
}
