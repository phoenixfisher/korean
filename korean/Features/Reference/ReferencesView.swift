//
//  ReferencesView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI

struct ReferencesView: View {
    var body: some View {
        List {
            ForEach(References.allCases) { reference in
                NavigationLink {
                    reference.view
                } label: {
                    Text(reference.displayName)
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("References")
        .navigationBarTitleDisplayMode(.large)
    }
}
