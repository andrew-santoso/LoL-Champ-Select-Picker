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
    let laneOpponentIndex: Int?
    let onSelect: (Int) -> Void
    let onToggleLaneOpponent: (Int) -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            ForEach(slots.indices, id: \.self) { index in
                VStack(spacing: 2) {
                    SlotView(
                        champion: slots[index],
                        isCurrent: index == currentIndex) {
                        onSelect(index)
                    }
                    
                    LaneMarkerButton(isOn: index == laneOpponentIndex) {
                        onToggleLaneOpponent(index)
                    }
                }
            }
        }
    }
}


