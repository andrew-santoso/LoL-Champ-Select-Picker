//
//  ChampPoolView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/1/26.
//

import Foundation
import SwiftUI

struct ChampPoolView: View {
    
    let onMenuTap: () -> Void
    
    var body: some View {
        NavigationStack {
            Text("My Champ Pool")
                .navigationTitle("My Champ Pool")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    HamburgerMenuButton {
                        onMenuTap()
                    }
                }
        }
    }
}
