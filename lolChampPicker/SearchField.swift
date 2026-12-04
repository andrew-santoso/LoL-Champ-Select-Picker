//
//  SearchField.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/13/26.
//

import SwiftUI

struct SearchField: View {
    
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    
    var body: some View {
        TextField("Search Champion", text: $text)
            .focused(isFocused)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .padding(12)
            .background(.quaternary, in: .rect(cornerRadius: 12))
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.bar)
    }
}
