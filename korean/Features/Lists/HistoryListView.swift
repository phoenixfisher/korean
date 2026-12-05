//
//  HistoryListView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI
import SwiftData

struct HistoryListView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(
        filter: #Predicate<EntryRecord> { record in
            record.lastViewedAt != nil
        },
        sort: \EntryRecord.lastViewedAt,
        order: .reverse
    ) private var records: [EntryRecord]
    
    private var recordsByDay: [(date: Date, records: [EntryRecord])] {
        let calendar = Calendar.current
        
        let groupedRecords = Dictionary(grouping: records) { record in
            calendar.startOfDay(for: record.lastViewedAt ?? .distantPast)
        }

        return groupedRecords
            .map { (date: $0.key, records: $0.value) }
            .sorted { $0.date > $1.date }
    }
    
    @State private var confirmClear: Bool = false
    
    var body: some View {
        Group {
            if records.isEmpty {
                let message = Text("Entries you have searched in the past will appear here.")
                ContentUnavailableView("Search History is Empty", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90", description: message)
            } else {
                List {
                    ForEach(recordsByDay, id: \.date) { group in
                        Section {
                            ForEach(group.records) { record in
                                let summary = record.summary

                                NavigationLink {
                                    DictionaryEntryView(summary: summary, shouldRecordHistory: false)
                                } label: {
                                    EntryNavLabelView(entry: summary)
                                }
                            }
                            .onDelete { offsets in
                                for index in offsets {
                                    let record = group.records[index]
                                    record.lastViewedAt = nil

                                    if record.favoritedAt == nil {
                                        modelContext.delete(record)
                                    }
                                }
                            }
                        } header: {
                            let date = group.date
                            if Calendar.current.isDateInToday(date) {
                                Text("Today")
                            } else if Calendar.current.isDateInYesterday(date) {
                                Text("Yesterday")
                            } else {
                                Text(date, format: .dateTime.weekday(.abbreviated).month(.wide).day())
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("Clear", role: .destructive) {
                                confirmClear = true
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                        }
                        .confirmationDialog("Clear history?", isPresented: $confirmClear) {
                            Button("Clear All History", role: .destructive) {
                                for record in records {
                                    record.lastViewedAt = nil
                                    
                                    if record.favoritedAt == nil {
                                        modelContext.delete(record)
                                    }
                                }
                            }
                        } message: {
                            Text("This action will clear your entire search history and cannot be undone.")
                        }
                    }
                }
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.automatic)
    }
}

#Preview {
    NavigationStack {
        HistoryListView()
    }
    .modelContainer(for: EntryRecord.self, inMemory: true)
}
