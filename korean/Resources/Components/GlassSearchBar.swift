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
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        GlassEffectContainer {
            HStack(spacing: 10) {
                Button {
                    isFocused.wrappedValue = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        
                        TextField(placeholder, text: $text)
                            .focused(isFocused)
                            .submitLabel(.done)
                            .autocorrectionDisabled()
                            .fixedSize(horizontal: !isFocused.wrappedValue && text.isEmpty, vertical: false)
                        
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
                
                if isFocused.wrappedValue || !text.isEmpty {
                    Button {
                        text = ""
                        isFocused.wrappedValue = false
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
        .animation(.smooth(duration: 0.5), value: isFocused.wrappedValue)
    }
}

//#Preview {
//    @Previewable @State var searchText = ""
//    var isFocused: FocusState<Bool>.Binding
//    GlassSearchBar(text: $searchText, isFocused: isFocused)
//}
