//
//  ChampionSearch.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/13/26.
//

import Foundation

nonisolated struct ChampionSearch {
    let champions: [Champion]
    let aliases: [String: [String]]
    
    func matches(for query: String) -> [Champion] {
        let q = query.searchKey
        guard !q.isEmpty else { return [] }
        return champions
            .compactMap { champion in
                tier(for: champion, query: q).map { (champion, $0) }
            }
            .sorted { ($0.1, $0.0.name) < ($1.1, $1.0.name) }
            .map(\.0)
    }
    
    /// Returns numerical score for how well a champion matches the search query.
    /// Lower numbers are better matches.
    private func tier(for champion: Champion, query q: String) -> Int? {
        let name = champion.name.searchKey
        let nicknames = (aliases[champion.id] ?? []).map(\.searchKey)
        
        if nicknames.contains(q) { return 1 }
        if name.hasPrefix(q) { return 2 }
        if nicknames.contains(where: { $0.hasPrefix(q) }) { return 3 }
        if name.contains(q) { return 4 }
        
        return nil
    }
}
