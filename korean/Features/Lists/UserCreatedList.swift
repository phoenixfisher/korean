//
//  UserCreatedLists.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

struct UserCreatedList: Identifiable {
    let id: Int64
    let name: String = "Saved Word List"
    let icon: ListIcon
    let items: [DictionaryEntry]
}

struct ListIcon: Identifiable {
    let symbol: String = "list.bullet"
    var id: String { symbol }
//    let type: ListIconType
//    var id: String { "\(type.rawValue):\(symbol)" }
    
//    static let availableSymbols: [String] = [
//        "character.book.closed",
//        "character.bubble",
//        "character",
//        "textformat.abc",
//        "list.bullet",
//        "list.number",
//        "checkmark.circle",
//        "bookmark",
//        "pencil",
//        "speaker.wave.2",
//        "arrow.trianglehead.2.clockwise.rotate.90",
//        "graduationcap"
//    ]
//    
//    static let availableEmojis: [String] = [
//        "📚", "📖", "📝", "✏️", "💡", "⭐",
//        "🌱", "🌸", "☀️", "🌙", "☕", "🍜",
//        "🐱", "🐻", "🎧", "🎵", "❤️", "🍀"
//    ]
}

//enum ListIconType: String {
//    case sfSymbol
//    case emoji
//}
