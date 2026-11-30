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
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty, limit > 0 else { return [] }
        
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
                    ORDER BY s.sense_number
                    LIMIT 1
                ) AS english_lemma
            FROM entries AS e
            WHERE e.lemma LIKE ?1 ESCAPE '\\'
              AND EXISTS (
                  SELECT 1
                  FROM english_senses AS s
                  WHERE s.entry_id = e.id
                    AND s.english_lemma IS NOT NULL
                    AND trim(s.english_lemma) <> ''
              )
            ORDER BY
                CASE WHEN e.lemma = ?2 THEN 0 ELSE 1 END,
                e.lemma
            LIMIT ?3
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
        
        let prefixPattern = escapedLikePattern(trimmedQuery) + "%"
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        
        let prefixResult = prefixPattern.withCString { pointer in
            sqlite3_bind_text(statement, 1, pointer, -1, transient)
        }
        
        let exactResult = trimmedQuery.withCString { pointer in
            sqlite3_bind_text(statement, 2, pointer, -1, transient)
        }
        
        let limitResult = sqlite3_bind_int64(statement, 3, Int64(limit))
        
        guard
            prefixResult == SQLITE_OK,
            exactResult == SQLITE_OK,
            limitResult == SQLITE_OK else {
            throw StoreError.couldNotBind(String(cString: sqlite3_errmsg(db)))
        }
        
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
                    lemma: lemma,
                    englishLemma: string(from: statement, column: 2)
                )
                
                entries.append(entry)
                
            case SQLITE_DONE:
                return entries
                
            default:
                throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
                
            }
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
            
            return DictionaryEntry(
                id: sqlite3_column_int64(statement, 0),
                lemma: lemma,
                partOfSpeech: string(from: statement, column: 2),
                vocabularyLevel: string(from: statement, column: 3),
                origin: string(from: statement, column: 4),
                pronunciation: string(from: statement, column: 5),
                audioURL: string(from: statement, column: 6),
                senses: [],
                hanja: [],
                wordForms: nil,
                note: nil
            )
            
        case SQLITE_DONE:
            throw StoreError.entryNotFound(id)
            
        default:
            throw StoreError.couldNotRead(String(cString: sqlite3_errmsg(db)))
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
