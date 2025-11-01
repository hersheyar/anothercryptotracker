//
//  CryptoSearchView.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 11/1/25.
//

import SwiftUI

struct CryptoSearchView: View {
    @Binding var selectedSymbol: String
    @Binding var selectedPrice: Double?
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText = ""
    @State private var prices: [String: Double] = [:]
    @State private var isLoading = true
    
    private let api = PricesAPI()
    
    // Most popular cryptos
    private let topCryptos: [(symbol: String, name: String)] = [
        ("BTC", "Bitcoin"),
        ("ETH", "Ethereum"),
        ("BNB", "Binance Coin"),
        ("SOL", "Solana"),
        ("XRP", "Ripple"),
        ("USDC", "USD Coin"),
        ("ADA", "Cardano"),
        ("DOGE", "Dogecoin")
    ]
    
    var filteredCryptos: [(symbol: String, name: String)] {
        if searchText.isEmpty { return topCryptos }
        return topCryptos.filter {
            $0.symbol.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            Group {
                if isLoading {
                    ProgressView("Loading prices...")
                } else {
                    List(filteredCryptos, id: \.symbol) { crypto in
                        Button {
                            selectedSymbol = crypto.symbol
                            selectedPrice = prices[crypto.symbol]
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(crypto.symbol)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text(crypto.name)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if let price = prices[crypto.symbol] {
                                    Text("$\(price, specifier: "%.2f")")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blue)
                                } else {
                                    Text("--")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search crypto...")
                }
            }
            .navigationTitle("Select Cryptocurrency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .task { await loadPrices() }
    }
    
    private func loadPrices() async {
        isLoading = true
        do {
            let allSymbols = topCryptos.map { $0.symbol }
            
            // Split into chunks of 4 (API limit)
            for chunk in allSymbols.chunked(into: 4) {
                let priceData = try await api.fetchPrices(symbols: chunk)
                await MainActor.run {
                    for (symbol, cryptoPrice) in priceData {
                        prices[symbol] = cryptoPrice.price
                    }
                }
                print("Loaded prices chunk:", chunk)
            }
        } catch {
            print("Failed to load prices:", error)
        }
        isLoading = false
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
