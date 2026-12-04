//
//  EntryNavLabelView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI

struct EntryNavLabelView: View {
    let entry: DictionaryEntrySummary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.title)
                .fontWeight(.medium)
            
            Text(entry.subtext ?? "Translation unavailable")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}
