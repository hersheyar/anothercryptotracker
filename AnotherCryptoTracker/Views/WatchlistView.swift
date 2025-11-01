//
//  WatchlistView.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 11/1/25.
//

import SwiftUI

struct WatchlistView: View {
    @ObservedObject var vm: WatchlistVM
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                List {
                    ForEach(vm.symbols, id: \.self) { symbol in
                        HStack {
                            Text(symbol)
                                .font(.headline)
                            Spacer()
                            Button(action: {
                                vm.removeSymbol(symbol)
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                Divider()
                
                VStack(spacing: 12) {
                    if vm.symbols.count < 4 {
                        HStack {
                            TextField("Add symbol (e.g., BTC)", text: $vm.inputText)
                                .textInputAutocapitalization(.characters)
                                .textFieldStyle(.roundedBorder)
                            
                            Button("Add") {
                                vm.addSymbol(vm.inputText)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(vm.inputText.isEmpty)
                        }
                        .padding()
                    } else {
                        Text("Maximum 4 symbols reached")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                            .padding()
                    }
                }
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Watchlist")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear All") {
                        vm.clearAll()
                    }
                    .disabled(vm.symbols.isEmpty)
                }
            }
        }
    }
}

#Preview {
    WatchlistView(vm: WatchlistVM())
}
