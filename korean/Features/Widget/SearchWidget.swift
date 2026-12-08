//
//  SearchWidget.swift
//  korean
//
//  Created by Phoenix Fisher on 12/9/26.
//

import SwiftUI
import WidgetKit

struct SearchWidgetEntry: TimelineEntry {
    let date: Date
}

struct SearchWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> SearchWidgetEntry {
        SearchWidgetEntry(date: .now)
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (SearchWidgetEntry) -> Void
    ) {
        completion(SearchWidgetEntry(date: .now))
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<SearchWidgetEntry>) -> Void
    ) {
        let entry = SearchWidgetEntry(date: .now)
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct SearchWidgetView: View {
    var body: some View {
        ZStack/*(alignment: .topTrailing)*/ {
            Image(systemName: "magnifyingglass")
                .font(.title.weight(.semibold))
            
            Text("한")
                .font(.caption)
                .offset(x: -2, y: -1.5)
        }
        .scaleEffect(1.75)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Search Korean")
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct SearchWidget: Widget {
    let kind = "SearchWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: SearchWidgetProvider()
        ) { _ in
            SearchWidgetView()
                .widgetURL(URL(string: "korean://search"))
        }
        .configurationDisplayName("Search")
        .description("Tap to open The Korean App directly to an active search.")
        .supportedFamilies([.accessoryCircular])
    }
}

#Preview(as: .accessoryCircular) {
    SearchWidget()
} timeline: {
    SearchWidgetEntry(date: .now)
}
