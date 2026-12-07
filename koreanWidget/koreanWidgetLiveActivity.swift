//
//  koreanWidgetLiveActivity.swift
//  koreanWidget
//
//  Created by Phoenix Fisher on 12/7/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct koreanWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct koreanWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: koreanWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension koreanWidgetAttributes {
    fileprivate static var preview: koreanWidgetAttributes {
        koreanWidgetAttributes(name: "World")
    }
}

extension koreanWidgetAttributes.ContentState {
    fileprivate static var smiley: koreanWidgetAttributes.ContentState {
        koreanWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: koreanWidgetAttributes.ContentState {
         koreanWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: koreanWidgetAttributes.preview) {
   koreanWidgetLiveActivity()
} contentStates: {
    koreanWidgetAttributes.ContentState.smiley
    koreanWidgetAttributes.ContentState.starEyes
}
