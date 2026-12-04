//
//  ChampionPoolEntry.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/3/26.
//

import Foundation
import SwiftData

@Model
final class ChampionPoolEntry {
    #Unique<ChampionPoolEntry>([\.roleRaw, \.championID])
    
    var roleRaw: String // Role.rawValue
    var championID: String // Champion.id
    var addedAt: Date
    
    init(role: Role, championID: String) {
        self.roleRaw = role.rawValue
        self.championID = championID
        self.addedAt = .now
    }
}
