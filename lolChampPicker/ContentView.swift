//
//  ContentView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI

struct ContentView: View {
    
    let search: ChampionSearch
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
                    ChampSelectView(search: search) {
                        isDrawerOpen.toggle()
                    }
                case .champPool:
                    ChampPoolView {
                        isDrawerOpen.toggle()
                    }
                }
            }
        )
    }
}
