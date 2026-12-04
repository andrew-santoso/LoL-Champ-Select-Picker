//
//  HamburgerMenuButton.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/1/26.
//

import Foundation
import SwiftUI

struct HamburgerMenuButton: ToolbarContent {
    
    let action: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button("Menu", systemImage: "line.3.horizontal", action: action)
                .labelStyle(.iconOnly)
        }
    }
}
