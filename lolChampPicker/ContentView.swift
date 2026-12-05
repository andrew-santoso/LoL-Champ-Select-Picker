//
//  ContentView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI

struct ContentView: View {
    
    let search: ChampionSearch
    let champPoolStore: ChampPoolStore
    let champSelectModel: ChampSelectModel
    let recommendationModel: RecommendationModel
    
    @State private var isDrawerOpen = false
    @State private var page: Page = .champSelect
    
    var body: some View {
        DrawerView(
            isOpen: $isDrawerOpen,
            drawer: {
                DrawerMenu(current: page) { newPage in
                    page = newPage
                    isDrawerOpen = false
                }
            },
            content: {
                switch page {
                case .champSelect:
                    ChampSelectView(
                        search: search,
                        champSelectModel: champSelectModel,
                        champPoolStore: champPoolStore,
                        recommendationModel: recommendationModel
                    ) {
                        isDrawerOpen.toggle()
                    }
                case .champPool:
                    ChampPoolView(search: search, champPoolStore: champPoolStore) {
                        isDrawerOpen.toggle()
                    }
                }
            }
        )
    }
}
