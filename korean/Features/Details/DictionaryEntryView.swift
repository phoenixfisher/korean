//
//  DictionaryEntryView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI
import SwiftData

struct DictionaryEntryView: View {
    let summary: DictionaryEntrySummary
    let shouldRecordHistory: Bool
    
    private let dictionary = DictionaryStore()
    
    @Environment(\.modelContext) private var modelContext
    @Query private var matchingRecords: [EntryRecord]
    @Query(sort: \UserList.sortOrder) private var userLists: [UserList]
    
    @State private var entry: DictionaryEntry?
    @State private var errorMessage: String?
    
    @State private var createNewList: Bool = false
    @State private var newListTitle: String = ""
    
    private var record: EntryRecord? { matchingRecords.first }
    private var isFavorite: Bool { record?.favoritedAt != nil }
    
    init(summary: DictionaryEntrySummary, shouldRecordHistory: Bool = true) {
        self.summary = summary
        self.shouldRecordHistory = shouldRecordHistory

        _matchingRecords = Query(
            filter: #Predicate<EntryRecord> { record in
                record.entryID == summary.id
            }
        )
    }
    
    var body: some View {
        Group {
            if let entry {
                List {
                    Section {
//                        GeneralInfoRow(type: "Romanization", info: "NA")
                        if let pronunciation = entry.pronunciation {
                            GeneralInfoRow(type: "Pronunciation", info: pronunciation)
                        }
                    } header: {
                        HStack {
                            Text(entry.lemma)
                                .font(.largeTitle)
                                .bold()
                            
                            if !entry.hanja.isEmpty {
                                HStack(spacing: 2) {
                                    Text("(")
                                    ForEach(entry.hanja) { hanja in
                                        NavigationLink {
                                            HanjaView(hanja: hanja)
                                        } label: {
                                            Text(hanja.character)
                                        }
                                    }
                                    Text(")")
                                }
                                .font(.title)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.primary)
                    }
                    
                    if !entry.hanja.isEmpty {
                        Section("HANJA IN THIS WORD") {
                            ForEach(entry.hanja) { hanja in
                                HanjaRow(hanja: hanja)
                            }
                        }
                    }
                    
                    if !entry.senses.isEmpty {
                        ForEach(entry.senses) { sense in
                            DictionarySenseSection(
                                sense: sense,
                                showsSenseNumber: entry.senses.count > 1
                            )
                        }
                    }
                    
                    Section("MORE") {
                        Button("Add a note") { }
                        Button("Send feedback") { }
                    }
                }
                .listStyle(.grouped)
                .navigationTitle(entry.lemma)
            } else if let errorMessage {
                ContentUnavailableView(
                    "Entry unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(errorMessage)
                )
            } else {
                ProgressView()
            }
        }
        .navigationTitle(summary.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation {
                        toggleFavorite()
                    }
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                }
                .accessibilityLabel(isFavorite ? "Remove from Favorites" : "Add to Favorites")
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Text("Lists")
                    ForEach(userLists) { list in
                        let containsEntry = list.items.contains { $0.id == summary.id }
                        
                        Button {
                            if let index = list.items.firstIndex(where: { $0.id == summary.id }) {
                                list.items.remove(at: index)
                            } else {
                                list.items.append(summary)
                            }
                        } label: {
                            Label(list.name, systemImage: containsEntry ? "checkmark" : "")
                        }
                    }
                    
                    Divider()
                    
                    Button {
                        createNewList = true
                    } label: {
                        Label("New list", systemImage: "plus")
                    }
                } label: {
                    Label("Add to list", systemImage: "folder.badge.plus")
                }
                .menuActionDismissBehavior(.disabled)
            }
        }
        .alert("New list", isPresented: $createNewList) {
            TextField("Title", text: $newListTitle)
                .autocorrectionDisabled()
                .submitLabel(.done)
            
            Button("Cancel", role: .cancel) {
                newListTitle = ""
            }
            
            Button("Create", role: .confirm) {
                let title = newListTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                
                guard !title.isEmpty else { return }

                let nextOrder = (userLists.map(\.sortOrder).max() ?? -1) + 1
                let list = UserList(name: title, sortOrder: nextOrder)

                modelContext.insert(list)
                newListTitle = ""
            }
            .disabled(newListTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .keyboardShortcut(.defaultAction)
        }
        .task(id: summary.id) {
            await loadEntry()
        }
    }
    
    private func recordHistory() {
        if let record {
            record.lastViewedAt = .now
        } else {
            let newRecord = EntryRecord(kind: .word, summary: summary)
            newRecord.lastViewedAt = .now
            modelContext.insert(newRecord)
        }
    }
    
    private func toggleFavorite() {
        if let record {
            if record.favoritedAt == nil {
                record.favoritedAt = .now
            } else {
                record.favoritedAt = nil
                
                if record.lastViewedAt == nil {
                    modelContext.delete(record)
                }
            }
        } else {
            let newRecord = EntryRecord(kind: .word, summary: summary)
            newRecord.favoritedAt = .now
            modelContext.insert(newRecord)
        }
    }
    
    private func loadEntry() async {
        do {
            let loadedEntry = try await dictionary.entry(id: summary.id)
            try Task.checkCancellation()
            entry = loadedEntry
            if shouldRecordHistory {
                recordHistory()
            }
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func GeneralInfoRow(type: String, info: String) -> some View {
        HStack(spacing: 18) {
            Text(type)
                .foregroundStyle(Color.secondary)
                .frame(width: 100, alignment: .trailing)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            
            Text(info)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private func HanjaRow(hanja: HanjaEntry) -> some View {
        NavigationLink {
            HanjaView(hanja: hanja)
        } label: {
            HStack(spacing: 18) {
                Text(hanja.character)
                
                Text(hanja.englishDefinition ?? "English definition unavailable")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(Color.secondary)
                    .font(.callout)
            }
        }
    }
}

private struct DictionarySenseSection: View {
    let sense: DictionarySense
    let showsSenseNumber: Bool

    @State private var exampleLimit = 5
    @State private var showEnglishDef = true
    
    private var validExamples: [Example] {
        sense.examples.filter { example in
            !example.korean
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .isEmpty
        }
    }

    private var shownExampleCount: Int {
        min(exampleLimit, validExamples.count)
    }

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 6) {
                if let englishLemma = sense.englishLemma {
                    Text(englishLemma)
                }

                HStack(alignment: .firstTextBaseline) {
                    Group {
                        if showEnglishDef,
                           let englishDefinition = sense.englishDefinition,
                           !englishDefinition.isEmpty {
                            Text(englishDefinition)
                        } else {
                            Text(sense.koreanDefinition)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if let englishDefinition = sense.englishDefinition,
                       !englishDefinition.isEmpty {
                        Button(showEnglishDef ? "한글" : "ABC") {
                            showEnglishDef.toggle()
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(.accent)
                        .font(.footnote)
                        .fontWeight(.semibold)
                    }
                }
                .font(.callout)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(validExamples.prefix(shownExampleCount)) { example in
                VStack(alignment: .leading, spacing: 4) {
                    Text(example.korean)

                    if let english = example.english,
                       !english.isEmpty {
                        Text(english)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if !validExamples.isEmpty {
                if shownExampleCount < validExamples.count {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            exampleLimit += 5
                        }
                    } label: {
                        HStack {
                            if shownExampleCount < validExamples.count {
                                Text("More...")
                            }
                            
                            Spacer()
                            
                            Text("\(shownExampleCount) of \(validExamples.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Text("All \(validExamples.count) examples are being shown.")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        } header: {
            if showsSenseNumber {
                Text("DEFINITION \(sense.number)")
            } else {
                Text("DEFINITION")
            }
        }
    }
}

#Preview {
    NavigationStack {
        DictionaryEntryView(
            summary: DictionaryEntrySummary(
                id: 53050,
                title: "한국어",
                subtext: "Korean language"
            )
        )
    }
    .modelContainer(for: EntryRecord.self, inMemory: true)
}
