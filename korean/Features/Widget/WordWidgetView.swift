//
//  WordWidgetView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import SwiftUI
import WidgetKit

struct WordWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: WordTimelineEntry

    var body: some View {
        Group {
            switch family {
            
                // MARK: Lock screen widgets
            case .accessoryCircular, .accessoryInline:
                Text("\(entry.word.title)")
                    .font(.title)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(entry.word.title)
                            .font(.headline)
                            .lineLimit(1)

                        if let hanja = entry.hanja {
                            Text("(\(hanja))")
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }

                    if let meaning = entry.word.subtext {
                        Text(meaning)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                
                // MARK: Home screen widgets
            case .systemSmall:
                SmallWordWidgetView(entry: entry)

            case .systemMedium:
                MediumWordWidgetView(entry: entry)

            default:
                VStack(alignment: .leading, spacing: 8) {
                    Text(entry.word.title)
                        .font(.largeTitle.bold())

                    if let meaning = entry.word.subtext {
                        Text(meaning)
                            .font(.body)
                    }
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

private struct SmallWordWidgetView: View {
    let entry: WordTimelineEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("오늘의 단어", systemImage: "character.book.closed")
                    .font(.caption2.weight(.semibold))
                    .widgetAccentable()

                Spacer()

                if let partOfSpeech = entry.partOfSpeech {
                    Text(partOfSpeech)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 4)

            Text(entry.word.title)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .lineLimit(2)
                .minimumScaleFactor(0.65)

            if let hanja = entry.hanja {
                Text(hanja)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if let meaning = entry.word.subtext {
                Text(meaning)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
    }
}

private struct MediumWordWidgetView: View {
    let entry: WordTimelineEntry

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Label("오늘의 단어", systemImage: "character.book.closed")
                    .font(.caption.weight(.semibold))
                    .widgetAccentable()

                Spacer()

                Text(entry.word.title)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)

                if let hanja = entry.hanja {
                    Text(hanja)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Divider()
                .overlay(.secondary.opacity(0.4))

            VStack(alignment: .leading, spacing: 8) {
                if let partOfSpeech = entry.partOfSpeech {
                    Text(partOfSpeech)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                if let meaning = entry.word.subtext {
                    Text(meaning)
                        .font(.headline)
                        .lineLimit(3)
                        .minimumScaleFactor(0.8)
                }

                Spacer()

                Label("Tap for details", systemImage: "arrow.up.forward")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
