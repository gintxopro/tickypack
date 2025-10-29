//
//  EditChecklistItemView.swift
//  tickypack
//
//  Created by OnePack on 19/10/25.
//

import SwiftUI

struct EditChecklistItemView: View {
    let trip: Trip
    let item: ChecklistItem
    @StateObject private var dataStore = DataStore.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var itemName: String
    @State private var selectedCategory: ChecklistCategory
    @State private var isEssential: Bool
    @State private var notes: String
    
    init(trip: Trip, item: ChecklistItem) {
        self.trip = trip
        self.item = item
        self._itemName = State(initialValue: item.name)
        self._selectedCategory = State(initialValue: item.category)
        self._isEssential = State(initialValue: item.isEssential)
        self._notes = State(initialValue: item.notes)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Información del Item")) {
                    TextField("Nombre del item", text: $itemName)
                    
                    Picker("Categoría", selection: $selectedCategory) {
                        ForEach(ChecklistCategory.allCases) { category in
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundColor(Color(category.color))
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                    
                    Toggle("Esencial", isOn: $isEssential)
                }
                
                Section(header: Text("Notas")) {
                    TextField("Notas adicionales", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Editar Item")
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
                    .disabled(itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveItem() {
        var updatedTrip = trip
        if let index = updatedTrip.checklist.firstIndex(where: { $0.id == item.id }) {
            updatedTrip.checklist[index].name = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
            updatedTrip.checklist[index].category = selectedCategory
            updatedTrip.checklist[index].isEssential = isEssential
            updatedTrip.checklist[index].notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            dataStore.updateTrip(updatedTrip)
        }
        dismiss()
    }
}