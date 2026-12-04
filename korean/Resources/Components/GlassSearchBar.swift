//
//  GlassSearchBar.swift
//  korean
//
//  Created by Phoenix Fisher on 11/17/26.
//

import SwiftUI

struct GlassSearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search"
    
    @FocusState private var isFocused: Bool

    var body: some View {
        GlassEffectContainer {
            HStack(spacing: 10) {
                Button {
                    isFocused = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        
                        TextField(placeholder, text: $text)
                            .focused($isFocused)
                            .submitLabel(.done)
                            .autocorrectionDisabled()
                            .fixedSize(horizontal: !isFocused && text.isEmpty, vertical: false)
                        
                        if !text.isEmpty {
                            Button {
                                text = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(height: 44)
                    .padding(.horizontal, 14)
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
                
                if isFocused || !text.isEmpty {
                    Button {
                        text = ""
                        isFocused = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(Color.primary)
                    }
                    .frame(width: 44, height: 44)
                    .glassEffect(.regular.interactive(), in: .circle)
                    .accessibilityLabel("Cancel search")
                }
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.smooth(duration: 0.5), value: isFocused)
    }
}

#Preview {
    @Previewable @State var searchText = ""
    GlassSearchBar(text: $searchText)
}
