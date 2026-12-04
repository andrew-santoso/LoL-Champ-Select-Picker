//
//  BundledChampionRepository.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/13/26.
//

import Foundation

nonisolated struct BundledChampionRepository: ChampionRepostioryProviding {
    
    func allAliases() -> [String : [String]] {
        return loadBundled(ResourceName.aliases, as: AliasFile.self).aliases
    }
    
    func allChampions() -> [Champion] {
        return loadBundled(ResourceName.champions, as: ChampionFile.self).champions
    }
    
    private func loadBundled<T: Decodable>(_ name: String, as type: T.Type) -> T {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            fatalError("\(name).json is missing from the app bundle")
        }
        
        do {
            let data = try Data(contentsOf: url)
            let file = try JSONDecoder().decode(T.self, from: data)
            return file
        } catch {
            fatalError("Could not load \(name).json: \(error)")
        }
    }
}

private nonisolated enum ResourceName {
    static let champions = "champions"
    static let aliases = "aliases"
}
