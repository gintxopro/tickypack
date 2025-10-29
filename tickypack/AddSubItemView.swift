//
//  AddSubItemView.swift
//  tickypack
//
//  Created by OnePack on 19/10/25.
//

import SwiftUI

struct AddSubItemView: View {
    let trip: Trip
    let parentItem: ChecklistItem
    @StateObject private var dataStore = DataStore.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var subItemName = ""
    @State private var notes = ""
    @State private var subItems: [String] = [""]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Sub-items para \"\(parentItem.name)\"")) {
                    ForEach(subItems.indices, id: \.self) { index in
                        HStack {
                            TextField("Sub-item", text: $subItems[index])
                            
                            if subItems.count > 1 {
                                Button {
                                    subItems.remove(at: index)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    
                    Button {
                        subItems.append("")
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.green)
                            Text("Agregar otro sub-item")
                        }
                    }
                }
                
                Section(header: Text("Vista Previa")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "list.bullet")
                                .foregroundColor(.blue)
                            Text(parentItem.name)
                                .fontWeight(.semibold)
                        }
                        
                        ForEach(subItems.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }, id: \.self) { item in
                            HStack {
                                Rectangle()
                                    .frame(width: 2, height: 16)
                                    .foregroundColor(.secondary.opacity(0.3))
                                
                                Image(systemName: "circle")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                Text(item)
                                    .font(.caption)
                            }
                            .padding(.leading, 20)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Crear Sub-lista")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Crear") {
                        createSubItems()
                    }
                    .disabled(subItems.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                }
            }
        }
    }
    
    private func createSubItems() {
        let validSubItems = subItems
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { ChecklistSubItem(name: $0) }
        
        var updatedTrip = trip
        if let index = updatedTrip.checklist.firstIndex(where: { $0.id == parentItem.id }) {
            updatedTrip.checklist[index].subItems = validSubItems
            dataStore.updateTrip(updatedTrip)
        }
        dismiss()
    }
}