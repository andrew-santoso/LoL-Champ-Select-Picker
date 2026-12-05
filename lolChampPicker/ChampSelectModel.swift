//
//  ChampSelectModel.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/3/26.
//

import Foundation
import Observation

@Observable
final class ChampSelectModel {
    
    var selectedRole: Role = .mid
    var enemyChampions: [Champion?] = Array(repeating: nil, count: 5)
    var editingIndex: Int? = nil
    var laneOpponentIndex: Int? = nil
    
    var currentIndex: Int? {
        editingIndex ?? enemyChampions.firstIndex(of: nil)
    }
    
    func toggleLaneOpponent(slot index: Int) {
        laneOpponentIndex = (laneOpponentIndex == index) ? nil : index
    }
    
    func select(slot index: Int) {
        editingIndex = index
    }
    
    func pick(_ champion: Champion) {
        guard let index = currentIndex else { return } // all five filled
        enemyChampions[index] = champion
        editingIndex = nil
    }
    
    func reset() {
        selectedRole = .mid
        enemyChampions = Array(repeating: nil, count: 5)
        editingIndex = nil
        laneOpponentIndex = nil
    }
}
