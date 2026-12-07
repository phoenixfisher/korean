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
            case .accessoryInline:
                Text("\(entry.word.title) · \(entry.word.subtext ?? "")")

            case .accessoryRectangular:
                VStack(alignment: .leading) {
                    Text(entry.word.title)
                        .font(.headline)

                    if let meaning = entry.word.subtext {
                        Text(meaning)
                            .font(.caption)
                    }
                }

            default:
                VStack(alignment: .leading, spacing: 8) {
                    Text("오늘의 단어")
                        .font(.caption)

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
