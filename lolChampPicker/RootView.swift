//
//  RootView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI

@main
struct RootView: App {
    
    private let search: ChampionSearch
    
    init() {
        let repository = BundledChampionRepository()
        search = ChampionSearch(
            champions: repository.allChampions(),
            aliases: repository.allAliases()
        )
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(search: search)
        }
    }
}
