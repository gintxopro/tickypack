//
//  ContentView.swift
//  tickypack
//
//  Created by LURLAB on 15/10/25.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var cartManager = CartManager.shared
    
    var body: some View {
        TabView {
            TripsView()
                .tabItem {
                    Label("Checklists", systemImage: "checklist")
                }
            
            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "globe.americas.fill")
                }
            
            CartView()
                .tabItem {
                    Label("Carrito", systemImage: "cart")
                }
                .badge(cartManager.totalItems)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(Color.accentColor)
    }
}

#Preview {
    ContentView()
}
