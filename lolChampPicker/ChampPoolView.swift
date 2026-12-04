//
//  ChampPoolView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/1/26.
//

import Foundation
import SwiftUI

struct ChampPoolView: View {
    
    let search: ChampionSearch
    let champPoolStore: ChampPoolStore
    let onMenuTap: () -> Void
    
    var matches: [Champion] {
        search.matches(for: query).filter {
            let champsAlreadyInPool = champPoolStore.championsByRole[selection] ?? []
            return !champsAlreadyInPool.contains($0)
        }
    }
    
    @State var selection: Role = .mid
    @State private var query =  ""
    @FocusState private var isSearchFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                RoleBar(selection: $selection)
                
                if !query.isEmpty {
                    SearchResultsView(champions: matches, onPick: pick)
                } else {
                    List {
                        ForEach(champPoolStore.champions(for: selection)) { champion in
                            HStack {
                                Text(champion.name)
                                    .fontWeight(.semibold)
                            }
                            .swipeActions {
                                Button("Remove", role: .destructive) {
                                    champPoolStore.remove(champion, from: selection)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.horizontal)
            .safeAreaInset(edge: .bottom) {
                SearchField(text: $query, isFocused: $isSearchFieldFocused)
            }
            .navigationTitle("My Champ Pool")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                HamburgerMenuButton {
                    isSearchFieldFocused = false
                    onMenuTap()
                }
            }
        }
    }
    
//    private func select(slot index: Int) {
//        query = ""
//        isSearchFieldFocused = true
//    }
    
    private func pick(_ champion: Champion) {
        champPoolStore.add(champion, to: selection)
        query = ""
    }
}
