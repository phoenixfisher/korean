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
}

struct WordProvider: TimelineProvider {
    func placeholder(in context: Context) -> WordTimelineEntry {
        WordTimelineEntry(
            date: .now,
            word: DictionaryEntrySummary(
                id: 1,
                title: "오늘",
                subtext: "today"
            )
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
            let word = (try? await DictionaryStore().randomEntrySummary())
                ?? placeholder(in: context).word
            completion(WordTimelineEntry(date: .now, word: word))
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
                entries.append(WordTimelineEntry(date: date, word: word))
            }

            completion(Timeline(entries: entries, policy: .atEnd))
        }
    }
}
