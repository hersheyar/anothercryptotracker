//
//  AddEditHoldingView.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import SwiftUI

struct AddEditHoldingView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var vm: HoldingsVM

    @State private var symbol = ""
    @State private var buyPrice = ""
    @State private var note = ""
    @State private var showSearch = false
    @State private var selectedPrice: Double?

    var body: some View {
        NavigationView {
            Form {
                Section("Symbol") {
                    HStack {
                        TextField("e.g. BTC", text: $symbol)
                            .textInputAutocapitalization(.characters)
                            .disableAutocorrection(true)
                        
                        Button {
                            showSearch = true
                        } label: {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.blue)
                        }
                        .sheet(isPresented: $showSearch) {
                            CryptoSearchView(
                                selectedSymbol: $symbol,
                                selectedPrice: $selectedPrice
                            )
                        }
                    }

                    if let price = selectedPrice {
                        Text("Current price: $\(price, specifier: "%.2f")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Section("Buy Price") {
                    TextField("Enter price", text: $buyPrice)
                        .keyboardType(.decimalPad)
                }

                Section("Note") {
                    TextField("Optional note", text: $note)
                }
            }
            .navigationTitle("Add Holding")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHolding()
                    }
                    .disabled(symbol.isEmpty || Double(buyPrice) == nil)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func saveHolding() {
        guard let price = Double(buyPrice) else { return }
        vm.addHolding(
            symbol: symbol.uppercased(),
            buyPrice: price,
            note: note.isEmpty ? nil : note
        )
        dismiss()
    }
}
