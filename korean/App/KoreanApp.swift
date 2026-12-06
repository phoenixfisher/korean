//
//  KoreanApp.swift
//  korean
//
//  Created by Phoenix Fisher on 12/2/26.
//

import SwiftUI
import SwiftData

@main
struct KoreanApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [EntryRecord.self, UserList.self, StudySession.self, StudyReviewRecord.self])
    }
}
