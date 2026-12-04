//
//  EnemySlotsView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI

struct EnemySlotsView: View {
    
    var slots: [Champion?]
    let currentIndex: Int?
    let onSelect: (Int) -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            ForEach(slots.indices, id: \.self) { index in
                SlotView(
                    name: slots[index]?.name,
                    isCurrent: index == currentIndex) {
                    onSelect(index)
                }
            }
        }
    }
}


