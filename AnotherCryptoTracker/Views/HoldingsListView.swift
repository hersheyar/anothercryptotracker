//
//  HoldingsListView.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 11/1/25.
//

import SwiftUI

struct HoldingsListView: View {
    @ObservedObject var vm: HoldingsVM
    @State private var showingAddSheet = false

    var body: some View {
        NavigationView {
            ZStack {
                if vm.holdings.isEmpty {
                    emptyState
                } else {
                    holdingsList
                }
            }
            .navigationTitle("My Holdings")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    refreshButton
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditHoldingView(vm: vm)
            }
            .task {
                vm.loadHoldings()
                await vm.refreshPrices()
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bitcoinsign.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No Holdings Yet")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Tap + to add your first crypto holding")
                .foregroundColor(.secondary)
            Button("Add Holding") {
                showingAddSheet = true
            }
            .buttonStyle(.borderedProminent)
        }
        .multilineTextAlignment(.center)
        .padding()
    }

    // MARK: - Holdings List
    private var holdingsList: some View {
        List {
            ForEach(vm.holdings) { holding in
                HoldingRow(holding: holding, vm: vm)
                    .swipeActions {
                        Button(role: .destructive) {
                            vm.deleteHolding(holding)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }

    // MARK: - Refresh
    private var refreshButton: some View {
        Button {
            Task {
                await vm.refreshPrices()
            }
        } label: {
            Image(systemName: "arrow.clockwise")
        }
    }
}

// MARK: - Holding Row
struct HoldingRow: View {
    let holding: Holding
    @ObservedObject var vm: HoldingsVM

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(holding.symbol ?? "Unknown")
                    .font(.headline)
                Spacer()

                if let current = vm.currentPrice(for: holding.symbol ?? "") {
                    Text("Current: $\(current, specifier: "%.2f")")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                } else {
                    Text("No price")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            if let delta = vm.delta(for: holding),
               let percent = vm.percentChange(for: holding) {
                HStack(spacing: 6) {
                    Image(systemName: delta >= 0 ? "arrow.up.right" : "arrow.down.right")
                    Text("\(delta >= 0 ? "+" : "-")$\(abs(delta), specifier: "%.2f") (\(abs(percent), specifier: "%.2f")%)")
                }
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(delta >= 0 ? .green : .red)
            }

            HStack(spacing: 10) {
                Text("Buy: $\(holding.buyPrice, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if let date = holding.buyAt {
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if let note = holding.note, !note.isEmpty {
                Text(note)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .italic()
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 8)
    }
}
