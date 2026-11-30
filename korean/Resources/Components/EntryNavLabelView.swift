//
//  EntryNavigationLabelView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI

struct EntryNavLabelView: View {
    let entry: DictionaryEntrySummary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.lemma)
                .font(.headline)
            
            Text(entry.englishLemma ?? "Translation unavailable")
                    .font(.subheadline)
                    .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}
