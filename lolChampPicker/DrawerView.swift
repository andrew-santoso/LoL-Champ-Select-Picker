//
//  DrawerView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/16/26.
//

import SwiftUI

struct DrawerView<Drawer: View, Content: View>: View {
    
    @Binding var isOpen: Bool
    @ViewBuilder let drawer: Drawer
    @ViewBuilder let content: Content
    
    private let drawerWidth: CGFloat = 300
    
    var body: some View {
        ZStack(alignment: .leading) {
            drawer
                .frame(width: drawerWidth)
                .frame(maxHeight: .infinity)
                .background(.background)
            
            content
                .overlay {
                    if isOpen {
                        Color.black
                            .opacity(isOpen ? 0.3 : 0)
                            .allowsHitTesting(isOpen)
                            .onTapGesture {
                                isOpen = false
                            }
                            .ignoresSafeArea()
                    }
                }
                .offset(x: isOpen ? drawerWidth : 0)
        }
        .animation(.snappy(duration: 0.25), value: isOpen)
    }
}
