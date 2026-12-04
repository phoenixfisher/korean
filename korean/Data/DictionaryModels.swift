//
//  DictionaryModels.swift
//  korean
//
//  Created by Phoenix Fisher on 11/30/26.
//

// Lightweight reference
struct DictionaryEntrySummary: Identifiable, Sendable, Codable, Hashable {
    let id: Int64
    let title: String
    let subtext: String?
}

// Full db entry
struct DictionaryEntry: Identifiable, Sendable {
    let id: Int64
    let lemma: String
    let partOfSpeech: String?
    let vocabularyLevel: String?
    let origin: String?
    let pronunciation: String?
    let audioURL: String?
    let senses: [DictionarySense]
    let hanja: [HanjaEntry]
    let wordForms: String?
    var note: String?
}

struct DictionarySense: Identifiable {
    let id: Int64
    let number: Int64
    let englishLemma: String?
    let koreanDefinition: String
    let englishDefinition: String?
    let examples: [Example]
}

struct Example: Identifiable, Hashable {
    let id: Int64
    let korean: String
    let english: String?
}

struct HanjaEntry: Identifiable {
    var id: String { character }
    
    let character: String
    let readings: [HanjaReading]
    let englishDefinition: String?
}

struct HanjaReading: Identifiable {
    let id: Int64
    let reading: String
    let koreanHuneum: String
}
