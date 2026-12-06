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
    
    @Query(sort: \UserList.sortOrder) private var userLists: [UserList]
    @Query(
        filter: #Predicate<EntryRecord> { $0.lastViewedAt != nil },
        sort: \EntryRecord.lastViewedAt,
        order: .reverse
    ) private var records: [EntryRecord]
    
    private var recordsByDay: [(date: Date, records: [EntryRecord])] {
        let calendar = Calendar.current
        let groupedRecords = Dictionary(grouping: records) {  calendar.startOfDay(for: $0.lastViewedAt ?? .distantPast) }

        return groupedRecords
            .map { (date: $0.key, records: $0.value) }
            .sorted { $0.date > $1.date }
    }
    
    private var allSelectedAreFavorites: Bool {
        let selectedRecords = records.filter {
            selectedEntryIDs.contains($0.entryID)
        }

        return !selectedRecords.isEmpty &&
            selectedRecords.allSatisfy { $0.favoritedAt != nil }
    }
    
    @State private var editMode: EditMode = .inactive
    @State private var selectedEntryIDs: Set<Int64> = []
    @State private var confirmClear: Bool = false
    
    var body: some View {
        Group {
            if records.isEmpty {
                let message = Text("Entries you have searched in the past will appear here.")
                ContentUnavailableView("Search History is Empty", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90", description: message)
            } else {
                List(selection: $selectedEntryIDs) {
                    ForEach(recordsByDay, id: \.date) { group in
                        Section {
                            ForEach(group.records) { record in
                                let summary = record.summary

                                NavigationLink {
                                    DictionaryEntryView(summary: summary, shouldRecordHistory: false)
                                } label: {
                                    EntryNavLabelView(entry: summary)
                                }
                                .tag(record.entryID)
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
                        EditButton()
                    }
                    
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            if !editMode.isEditing {
                                Button("Select", systemImage: "checkmark.circle") {
                                    selectedEntryIDs.removeAll()
                                    editMode = .active
                                }
                            } else {
                                Button {
                                    toggleSelectedFavorites()
                                } label: {
                                    Label(
                                        allSelectedAreFavorites ? "Unfavorite" : "Favorite",
                                        systemImage: allSelectedAreFavorites ? "heart.slash" : "heart"
                                    )
                                }
                                .disabled(selectedEntryIDs.isEmpty)
                                
                                Menu("Add to List", systemImage: "plus") {
                                    ForEach(userLists) { list in
                                        Button(list.name) {
                                            addSelectedEntries(to: list)
                                        }
                                    }
                                }
                                .disabled(selectedEntryIDs.isEmpty || userLists.isEmpty)
                            }
                            
                            Divider()
                            
                            Button("Clear All", systemImage: "trash", role: .destructive) {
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
        .environment(\.editMode, $editMode)
        .onChange(of: editMode) { _, mode in
            if !mode.isEditing {
                selectedEntryIDs.removeAll()
            }
        }
    }
    
    private func addSelectedEntries(to list: UserList) {
        let selectedEntries = records
            .filter { selectedEntryIDs.contains($0.entryID) }
            .map(\.summary)

        var items = list.items
        let existingIDs = Set(items.map(\.id))

        items.append(
            contentsOf: selectedEntries.filter {
                !existingIDs.contains($0.id)
            }
        )

        list.items = items
        selectedEntryIDs.removeAll()
        editMode = .inactive
    }

    private func toggleSelectedFavorites() {
        let selectedRecords = records.filter {
            selectedEntryIDs.contains($0.entryID)
        }

        if selectedRecords.allSatisfy({ $0.favoritedAt != nil }) {
            selectedRecords.forEach { $0.favoritedAt = nil }
        } else {
            let now = Date.now

            for record in selectedRecords where record.favoritedAt == nil {
                record.favoritedAt = now
            }
        }

        selectedEntryIDs.removeAll()
        editMode = .inactive
    }
}

#Preview {
    NavigationStack {
        HistoryListView()
    }
    .modelContainer(for: [EntryRecord.self, UserList.self], inMemory: true)
}
