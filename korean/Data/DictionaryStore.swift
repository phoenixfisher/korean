//
//  DictionaryStore.swift
//  korean
//
//  Created by Phoenix Fisher on 11/30/26.
//

import Foundation
import SQLite3

actor DictionaryStore {
    enum StoreError: LocalizedError {
        case missingDatabase
        case couldNotOpen(String)
        case couldNotBePrepared(String)
        case couldNotBind(String)
        case couldNotRead(String)
        case entryNotFound(Int64)
        
        var errorDescription: String? {
            switch self {
            case .missingDatabase: "The dictionary database is missing."
            case .couldNotOpen(let message): "The dictionary could not be opened: \(message)."
            case .couldNotBePrepared(let message): "The dictionary search could not be prepared: \(message)."
            case .couldNotBind(let message): "The dictionary search values could not be bound: \(message)."
            case .couldNotRead(let message): "The dictionary search failed: \(message)."
            case .entryNotFound(let id): "The dictionary entry \(id) could not be found."
            }
        }
    }
    
    private func openDatabase() throws -> OpaquePointer {
        guard let dbURL = Bundle.main.url(forResource: "KoreanDictionary", withExtension: "sqlite") else { throw StoreError.missingDatabase }
        
        var db: OpaquePointer?
        
        let result = sqlite3_open_v2(
            dbURL.path,
            &db,
            SQLITE_OPEN_READONLY | SQLITE_OPEN_NOMUTEX,
            nil
        )
        
        guard result == SQLITE_OK, let db else {
            let message = db.map {
                String(cString: sqlite3_errmsg($0))
            } ?? "Unknown SQLite error"
            
            if let db {
                sqlite3_close_v2(db)
            }
            
            throw StoreError.couldNotOpen(message)
        }
        
        return db
    }
    
    // General search returning lightweight result list
    func search(for query: String, limit: Int = 100) throws -> [DictionaryEntrySummary] {
        // Check validity of query
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty, limit > 0 else { return [] }
        
        // Init database
        let db = try openDatabase()
        defer { sqlite3_close_v2(db) }
        
        let sql = """
            WITH ranked_matches AS (
                SELECT
                    e.id,
                    e.lemma,
                    e.jamo_lemma,
                    e.initial_lemma,
                    s.english_lemma,
                    ROW_NUMBER() OVER (
                        PARTITION BY e.id
                        ORDER BY
                            CASE
                                WHEN s.english_lemma LIKE ?2
                                    ESCAPE '\\'
                                    COLLATE NOCASE
                                THEN 0
                                ELSE 1
                            END,
                            s.sense_number,
                            s.id
                    ) AS match_rank
                FROM entries AS e
                JOIN english_senses AS s
                    ON s.entry_id = e.id
                    AND s.english_lemma IS NOT NULL
                    AND trim(s.english_lemma) <> ''
                WHERE e.lemma LIKE ?1 ESCAPE '\\'
                   OR s.english_lemma LIKE ?2
                        ESCAPE '\\'
                        COLLATE NOCASE
                   OR e.jamo_lemma LIKE ?3 ESCAPE '\\'
                   OR e.initial_lemma LIKE ?4 ESCAPE '\\'
            )
            SELECT
                id,
                lemma,
                english_lemma
            FROM ranked_matches
            WHERE match_rank = 1
            ORDER BY
                CASE
                    WHEN lemma = ?5 THEN 0
                    WHEN lemma LIKE ?1 ESCAPE '\\' THEN 1
                    WHEN jamo_lemma LIKE ?3 ESCAPE '\\' THEN 2
                    WHEN initial_lemma LIKE ?4 ESCAPE '\\' THEN 3
                    ELSE 4
                END,
                lemma,
                id
            LIMIT ?6
            """
        
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)
        
        guard prepareResult == SQLITE_OK, let statement else {
            let message = String(cString: sqlite3_errmsg(db))
            
            if let statement {
                sqlite3_finalize(statement)
            }
            
            throw StoreError.couldNotBePrepared(message)
        }
        
        defer { sqlite3_finalize(statement) }
        
        // Pattern declarations
        let escapedQuery = escapedLikePattern(trimmedQuery)
        let koreanPrefixPattern = escapedQuery + "%"
        let englishContainsPattern = "%" + escapedQuery + "%"
        let decomposedQuery = trimmedQuery.decomposedStringWithCompatibilityMapping
        let jamoPrefixPattern = escapedLikePattern(decomposedQuery) + "%"
        let initialPrefixPattern = escapedQuery + "%"
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        
        // Bindings
        let koreanResult = koreanPrefixPattern.withCString { pointer in
            sqlite3_bind_text(statement, 1, pointer, -1, transient)
        }
        
        let englishResult = englishContainsPattern.withCString { pointer in
            sqlite3_bind_text(statement, 2, pointer, -1, transient)
        }
        
        let jamoResult = jamoPrefixPattern.withCString { pointer in
            sqlite3_bind_text(statement, 3, pointer, -1, transient)
        }
        
        let initialResult = initialPrefixPattern.withCString { pointer in
            sqlite3_bind_text(statement, 4, pointer, -1, transient)
        }
        
        let exactResult = trimmedQuery.withCString { pointer in
            sqlite3_bind_text(statement, 5, pointer, -1, transient)
        }
        
        let limitResult = sqlite3_bind_int64(statement, 6, Int64(limit))
        
        // Check binding results
        guard
            koreanResult == SQLITE_OK,
            englishResult == SQLITE_OK,
            jamoResult == SQLITE_OK,
            initialResult == SQLITE_OK,
            exactResult == SQLITE_OK,
            limitResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
        // Inject data
        var entries: [DictionaryEntrySummary] = []
        
        while true {
            let stepResult = sqlite3_step(statement)
            
            switch stepResult {
            case SQLITE_ROW:
                guard let lemma = string(from: statement, column: 1) else {
                    throw StoreError.couldNotRead("A dictionary entry was missing its lemma.")
                }
                
                let entry = DictionaryEntrySummary(
                    id: sqlite3_column_int64(statement, 0),
                    title: lemma,
                    subtext: string(from: statement, column: 2)
                )
                
                entries.append(entry)
                
            case SQLITE_DONE:
                return entries
                
            default:
                throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
                
            }
        }
    }
    
    // Retrieves a random lightweight entry for features such as the word widget.
    func randomEntrySummary() throws -> DictionaryEntrySummary {
        let db = try openDatabase()
        defer { sqlite3_close_v2(db) }

        let sql = """
            SELECT
                e.id,
                e.lemma,
                (
                    SELECT s.english_lemma
                    FROM english_senses AS s
                    WHERE s.entry_id = e.id
                      AND s.english_lemma IS NOT NULL
                      AND trim(s.english_lemma) <> ''
                    ORDER BY s.sense_number, s.id
                    LIMIT 1
                ) AS english_lemma
            FROM entries AS e
            ORDER BY RANDOM()
            LIMIT 1
            """

        var statement: OpaquePointer?
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)

        guard prepareResult == SQLITE_OK, let statement else {
            if let statement {
                sqlite3_finalize(statement)
            }

            throw StoreError.couldNotBePrepared(String(cString: sqlite3_errmsg(db)))
        }

        defer { sqlite3_finalize(statement) }

        switch sqlite3_step(statement) {
        case SQLITE_ROW:
            guard let title = string(from: statement, column: 1) else {
                throw StoreError.couldNotRead("A random dictionary entry was missing its lemma.")
            }

            return DictionaryEntrySummary(
                id: sqlite3_column_int64(statement, 0),
                title: title,
                subtext: string(from: statement, column: 2)
            )

        case SQLITE_DONE:
            throw StoreError.couldNotRead("The dictionary did not contain any entries.")

        default:
            throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
        }
    }

    // More specific database query retrieving individual entries
    func entry(id: Int64) throws -> DictionaryEntry {
        let db = try openDatabase()
        defer { sqlite3_close_v2(db) }
        
        let sql = """
            SELECT
                id,
                lemma,
                part_of_speech,
                vocabulary_level,
                origin,
                pronunciation,
                audio_url
            FROM entries
            WHERE id = ?1
            LIMIT 1
            """
        
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)
        
        guard prepareResult == SQLITE_OK, let statement else {
            throw StoreError.couldNotBePrepared(String(cString: sqlite3_errmsg(db)))
        }
        
        defer { sqlite3_finalize(statement) }
        
        let bindResult = sqlite3_bind_int64(statement, 1, id)
        
        guard bindResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
        switch sqlite3_step(statement) {
        case SQLITE_ROW:
            guard let lemma = string(from: statement, column: 1) else {
                throw StoreError.couldNotRead("Entry \(id) was missing its lemma.")
            }
            
            let entryID = sqlite3_column_int64(statement, 0)
            let partOfSpeech = string(from: statement, column: 2)
            let vocabularyLevel = string(from: statement, column: 3)
            let origin = string(from: statement, column: 4)
            let pronunciation = string(from: statement, column: 5)
            let audioURL = string(from: statement, column: 6)
            
            let senses = try senses(for: entryID, in: db)
            let hanja = try hanja(for: entryID, in: db)
            
            return DictionaryEntry(
                id: entryID,
                lemma: lemma,
                partOfSpeech: partOfSpeech,
                vocabularyLevel: vocabularyLevel,
                origin: origin,
                pronunciation: pronunciation,
                audioURL: audioURL,
                senses: senses,
                hanja: hanja,
                wordForms: nil,
                note: nil
            )
            
        case SQLITE_DONE:
            throw StoreError.entryNotFound(id)
            
        default:
            throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
        }
    }
    
    func wordsWithHanja(_ character: String) throws -> [DictionaryEntrySummary] {
        let db = try openDatabase()
        defer { sqlite3_close_v2(db) }
        
        let sql = """
            SELECT DISTINCT
                e.id,
                e.lemma,
                (
                    SELECT s.english_lemma
                    FROM english_senses AS s
                    WHERE s.entry_id = e.id
                      AND s.english_lemma IS NOT NULL
                      AND trim(s.english_lemma) <> ''
                    ORDER BY s.sense_number
                    LIMIT 1
                ) AS english_lemma
            FROM entry_hanja AS eh
            JOIN entries AS e
                ON e.id = eh.entry_id
            WHERE eh.hanja = ?1
            ORDER BY e.lemma, e.id
            """
        
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)
        
        guard prepareResult == SQLITE_OK, let statement else {
            throw StoreError.couldNotBePrepared(String(cString: sqlite3_errmsg(db)))
        }
        
        defer { sqlite3_finalize(statement) }
        
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        let bindResult = sqlite3_bind_text(statement, 1, character, -1, transient)
        
        guard bindResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
        var entries: [DictionaryEntrySummary] = []
        
        while true {
            let stepResult = sqlite3_step(statement)
            
            switch stepResult {
            case SQLITE_ROW:
                guard let title = string(from: statement, column: 1) else {
                    throw StoreError.couldNotRead("A dictionary entry was missing its lemma.")
                }
                
                let entry = DictionaryEntrySummary(
                    id: sqlite3_column_int64(statement, 0),
                    title: title,
                    subtext: string(from: statement, column: 2)
                )
                
                entries.append(entry)
                
            case SQLITE_DONE:
                return entries
                
            default:
                throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
                
            }
        }
    }
    
    // MARK: Helpers
    
    private func senses(for entryID: Int64, in db: OpaquePointer) throws -> [DictionarySense] {
        let sql = """
            SELECT
                id,
                sense_number,
                korean_definition,
                english_lemma,
                english_definition
            FROM english_senses
            WHERE entry_id = ?1
            ORDER BY sense_number, id
            """
        
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)
        
        guard prepareResult == SQLITE_OK, let statement else {
            if let statement {
                sqlite3_finalize(statement)
            }
            
            throw StoreError.couldNotBePrepared(String(cString: sqlite3_errmsg(db)))
        }
        
        defer { sqlite3_finalize(statement) }
        
        let bindResult = sqlite3_bind_int64(statement, 1, entryID)
        
        guard bindResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
        var senses: [DictionarySense] = []
        
        while true {
            switch sqlite3_step(statement) {
            case SQLITE_ROW:
                guard let koreanDefinition = string(from: statement, column: 2) else {
                    throw StoreError.couldNotRead("A sense was missing its korean definition.")
                }
                
                let senseID = sqlite3_column_int64(statement, 0)
                let senseNumber = sqlite3_column_int64(statement, 1)
                let englishLemma = string(from: statement, column: 3)
                let englishDefinition = string(from: statement, column: 4)
                
                let senseExamples = try examples(for: entryID, senseNumber: senseNumber, in: db)
                
                senses.append(
                    DictionarySense(
                        id: senseID,
                        number: senseNumber,
                        englishLemma: englishLemma,
                        koreanDefinition: koreanDefinition,
                        englishDefinition: englishDefinition,
                        examples: senseExamples
                    )
                )
                
            case SQLITE_DONE:
                return senses
                
            default:
                throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
            }
        }
    }
    
    private func examples(for entryID: Int64, senseNumber: Int64, in db: OpaquePointer) throws -> [Example] {
        let sql = """
            SELECT
                id,
                korean_text
            FROM examples
            WHERE entry_id = ?1
              AND sense_number = ?2
            ORDER BY id
            """
        
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)
        
        guard prepareResult == SQLITE_OK, let statement else {
            if let statement {
                sqlite3_finalize(statement)
            }
            
            throw StoreError.couldNotBePrepared(String(cString: sqlite3_errmsg(db)))
        }
        
        defer { sqlite3_finalize(statement) }
        
        let entryResult = sqlite3_bind_int64(statement, 1, entryID)
        let senseResult = sqlite3_bind_int64(statement, 2, senseNumber)
        
        guard entryResult == SQLITE_OK, senseResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
        var examples: [Example] = []
        
        while true {
            switch sqlite3_step(statement) {
            case SQLITE_ROW:
                guard let korean = string(from: statement, column: 1) else {
                    throw StoreError.couldNotRead("An example was missing its Korean text.")
                }
                
                examples.append(
                    Example(
                        id: sqlite3_column_int64(statement, 0),
                        korean: korean,
                        english: nil
                    )
                )
                
            case SQLITE_DONE:
                return examples
                
            default:
                throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
            }
        }
    }
    
    private func hanja(for entryID: Int64, in db: OpaquePointer) throws -> [HanjaEntry] {
        let sql = """
            SELECT
                hr.id,
                eh.hanja,
                hr.reading,
                hr.gloss,
                hg.english_definition,
                MIN(eh.origin_position) AS first_position
            FROM entry_hanja AS eh
            JOIN hanja_readings AS hr
                ON hr.hanja = eh.hanja
            LEFT JOIN hanja_english_gloss AS hg
                ON hg.hanja = eh.hanja
            WHERE eh.entry_id = ?1
            GROUP BY
                hr.id,
                eh.hanja,
                hr.reading,
                hr.gloss,
                hg.english_definition
            ORDER BY first_position, hr.id
            """
        
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, sql, -1, &statement, nil)
        
        guard prepareResult == SQLITE_OK, let statement else {
            if let statement {
                sqlite3_finalize(statement)
            }
            
            throw StoreError.couldNotBePrepared(String(cString: sqlite3_errmsg(db)))
        }
        
        defer { sqlite3_finalize(statement) }
        
        let bindResult = sqlite3_bind_int64(statement, 1, entryID)
        
        guard bindResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
        var hanja: [HanjaEntry] = []
        
        while true {
            switch sqlite3_step(statement) {
            case SQLITE_ROW:
                guard
                    let character = string(from: statement, column: 1),
                    let reading = string(from: statement, column: 2),
                    let koreanHuneum = string(from: statement, column: 3) else {
                    throw StoreError.couldNotRead("A Hanja entry was missing required information.")
                }
                
                let hanjaReading = HanjaReading(
                    id: sqlite3_column_int64(statement, 0),
                    reading: reading,
                    koreanHuneum: koreanHuneum
                )
                
                let englishDefinition = string(from: statement, column: 4)
                
                if let index = hanja.firstIndex(where:  { $0.character == character }) {
                    let existingEntry = hanja[index]
                    
                    hanja[index] = HanjaEntry(
                        character: existingEntry.character,
                        readings: existingEntry.readings + [hanjaReading],
                        englishDefinition: existingEntry.englishDefinition
                    )
                } else {
                    hanja.append(
                        HanjaEntry(
                            character: character,
                            readings: [hanjaReading],
                            englishDefinition: englishDefinition
                        )
                    )
                }
                
            case SQLITE_DONE:
                return hanja
                
            default:
                throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
            }
        }
    }
    
    private func escapedLikePattern(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "%", with: "\\%")
            .replacingOccurrences(of: "_", with: "\\_")
    }
    
    private func string(from statement: OpaquePointer, column: Int32) -> String? {
        guard sqlite3_column_type(statement, column) != SQLITE_NULL, let text = sqlite3_column_text(statement, column) else {
            return nil
        }
        
        return String(cString: text)
    }
}
