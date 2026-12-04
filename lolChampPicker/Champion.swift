//
//  Champion.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import Foundation

nonisolated struct Champion: Identifiable, Codable, Hashable {
    let id: String
    let name: String
}

nonisolated struct ChampionFile: Codable {
    let version: String
    let champions: [Champion]
}
