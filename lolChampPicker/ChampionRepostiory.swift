//
//  ChampionRepostiory.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/13/26.
//

import SwiftUI

nonisolated protocol ChampionRepostioryProviding {
    func allChampions() -> [Champion]
    func allAliases() -> [String: [String]]
}
