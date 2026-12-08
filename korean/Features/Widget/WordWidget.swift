//
//  WordWidget.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import WidgetKit
import SwiftUI

struct WordWidget: Widget {
    let kind = "WordWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: WordProvider()
        ) { entry in
            WordWidgetView(entry: entry)
                .widgetURL(URL(string: "korean://entry/\(entry.word.id)"))
        }
        .configurationDisplayName("Korean Word")
        .description("Learn a Korean word throughout your day.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryInline,
            .accessoryRectangular
        ])
    }
}
