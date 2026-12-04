//
//  SearchResultsView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/13/26.
//

import SwiftUI

struct SearchResultsView: View {
    
    let champions: [Champion]
    let onPick: (Champion) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(champions.prefix(3), id: \.self) { champion in
                Button {
                    onPick(champion)
                } label: {
                    HStack {
                        Text(champion.name)
                        Spacer()
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
}
