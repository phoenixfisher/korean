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
