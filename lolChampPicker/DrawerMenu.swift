//
//  DrawerMenu.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/1/26.
//

import Foundation
import SwiftUI

struct DrawerMenu: View {
    
    var current: Page
    let onSelect: (Page) -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Champ Picker")
                .font(.title2.bold())
                .padding(.bottom, 16)
            
            ForEach(Page.allCases, id: \.self) { page in
                Button {
                    onSelect(page)
                } label: {
                    Text(page.title)
                        .fontWeight(page == current ? . semibold : .regular)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
