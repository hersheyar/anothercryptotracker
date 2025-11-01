//
//  ContentView.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import SwiftUI

struct MainView: View {
    @StateObject private var holdingsVM = HoldingsVM()
    @StateObject private var watchlistVM = WatchlistVM()
    
    var body: some View {
        TabView {
            HoldingsListView(vm: holdingsVM)
                .tabItem {
                    Label("Holdings", systemImage: "dollarsign.circle.fill")
                }
            
            WatchlistView(vm: watchlistVM)
                .tabItem {
                    Label("Watchlist", systemImage: "list.bullet")
                }
        }
    }
}

#Preview {
    MainView()
}
