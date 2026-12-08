//
//  WordProvider.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import SwiftUI
import WidgetKit

struct WordTimelineEntry: TimelineEntry {
    let date: Date
    let word: DictionaryEntrySummary
    let hanja: String?
    let partOfSpeech: String?
}

struct WordProvider: TimelineProvider {
    func placeholder(in context: Context) -> WordTimelineEntry {
        WordTimelineEntry(
            date: .now,
            word: DictionaryEntrySummary(
                id: 1,
                title: "단어",
                subtext: "english translation"
            ),
            hanja: "單語",
            partOfSpeech: "명사"
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (WordTimelineEntry) -> Void
    ) {
        guard !context.isPreview else {
            completion(placeholder(in: context))
            return
        }

        Task {
            let store = DictionaryStore()
            let word = (try? await store.randomEntrySummary())
                ?? placeholder(in: context).word
            let entry = await makeEntry(date: .now, word: word, store: store)
            completion(entry)
        }
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<WordTimelineEntry>) -> Void
    ) {
        Task {
            let calendar = Calendar.current
            let store = DictionaryStore()
            var entries: [WordTimelineEntry] = []

            for dayOffset in 0..<7 {
                guard let date = calendar.date(
                    byAdding: .day,
                    value: dayOffset,
                    to: .now
                ) else {
                    continue
                }

                let word = (try? await store.randomEntrySummary())
                    ?? placeholder(in: context).word
                let entry = await makeEntry(date: date, word: word, store: store)
                entries.append(entry)
            }

            completion(Timeline(entries: entries, policy: .atEnd))
        }
    }

    private func makeEntry(
        date: Date,
        word: DictionaryEntrySummary,
        store: DictionaryStore
    ) async -> WordTimelineEntry {
        guard let details = try? await store.entry(id: word.id) else {
            return WordTimelineEntry(
                date: date,
                word: word,
                hanja: nil,
                partOfSpeech: nil
            )
        }

        return WordTimelineEntry(
            date: date,
            word: word,
            hanja: details.hanja.isEmpty ? nil : details.origin,
            partOfSpeech: details.partOfSpeech
        )
    }
}
