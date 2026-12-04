//
//  ChampPoolStore.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/3/26.
//

import Foundation
import Observation
import SwiftData

@Observable
final class ChampPoolStore {
    
    private let context: ModelContext
    private(set) var championsByRole: [Role: [Champion]] = [:]
    private let championsByID: [String: Champion]
    
    init(context: ModelContext, champions: [Champion]) {
        self.context = context
        self.championsByID = Dictionary(uniqueKeysWithValues: champions.map { ($0.id, $0) })
        load()
    }
    
    /// Copies what's saved on disk into the in-memory dictionary. Runs once, at launch.
    private func load() {
        let descriptor = FetchDescriptor<ChampionPoolEntry>(sortBy: [SortDescriptor(\.addedAt)])
        let entries = (try? context.fetch(descriptor)) ?? []
        for entry in entries {
            guard let role = Role(rawValue: entry.roleRaw),
                  let champion = championsByID[entry.championID] else { continue }
            
            championsByRole[role, default: []].append(champion)
        }
    }
    
    func champions(for role: Role) -> [Champion] {
        championsByRole[role] ?? []
    }
    
    func add(_ champion: Champion, to role: Role) {
        // Skip if already in pool
        if champions(for: role).contains(champion) {
            return
        }
        
        // Append
        championsByRole[role, default: []].append(champion)
        
        // Add row to database
        context.insert(ChampionPoolEntry(role: role, championID: champion.id))
        try? context.save()
    }
    
    func remove(_ champion: Champion, from role: Role) {
        // Remove from dictionary
        championsByRole[role]?.removeAll { $0 == champion }
        
        // Remove row in database
        let roleRaw = role.rawValue
        let id = champion.id
        try? context.delete(
            model: ChampionPoolEntry.self,
            where: #Predicate { $0.roleRaw == roleRaw && $0.championID == id }
        )
        try? context.save()
    }
}
