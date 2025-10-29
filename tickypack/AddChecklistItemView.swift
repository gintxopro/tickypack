//
//  AddChecklistItemView.swift
//  tickypack
//
//  Created by OnePack on 16/10/25.
//

import SwiftUI

struct AddChecklistItemView: View {
    let trip: Trip
    let preselectedCategory: ChecklistCategory?
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataStore = DataStore.shared
    
    @State private var itemName = ""
    @State private var selectedCategory: ChecklistCategory
    @State private var isEssential = false
    @State private var notes = ""
    
    init(trip: Trip, preselectedCategory: ChecklistCategory? = nil) {
        self.trip = trip
        self.preselectedCategory = preselectedCategory
        self._selectedCategory = State(initialValue: preselectedCategory ?? .other)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Información del Item") {
                    TextField("Nombre del item", text: $itemName)
                    
                    Picker("Categoría", selection: $selectedCategory) {
                        ForEach(ChecklistCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Toggle("Item esencial", isOn: $isEssential)
                }
                
                Section("Notas") {
                    TextField("Notas adicionales (opcional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Nuevo Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveItem()
                    }
                    .disabled(itemName.isEmpty)
                }
            }
        }
    }
    
    private func saveItem() {
        let newItem = ChecklistItem(
            name: itemName,
            category: selectedCategory,
            isEssential: isEssential,
            notes: notes
        )
        
        var updatedTrip = trip
        updatedTrip.checklist.append(newItem)
        
        dataStore.updateTrip(updatedTrip)
        dismiss()
    }
}

#Preview {
    AddChecklistItemView(trip: Trip(
        name: "Test Trip",
        destination: "Test Destination",
        startDate: Date(),
        endDate: Date().addingTimeInterval(86400),
        type: .vacation
    ))
}