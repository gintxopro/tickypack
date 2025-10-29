//
//  TripDashboardView.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import SwiftUI

struct TripDashboardView: View {
    let trip: Trip
    @State private var selectedSegment: TripDashboardSegment = .checkList
    @StateObject private var dataStore = DataStore.shared
    
    // Color temático basado en el tipo de viaje
    private var themeColor: Color {
        switch trip.type.rawValue.lowercased() {
        case let type where type.contains("vacaciones") || type.contains("vacation"):
            return .orange
        case let type where type.contains("romántico") || type.contains("romantic"):
            return .red
        case let type where type.contains("negocios") || type.contains("business") || type.contains("conferencia"):
            return .blue
        case let type where type.contains("familia") || type.contains("family"):
            return .green
        case let type where type.contains("aventura") || type.contains("adventure"):
            return .purple
        case let type where type.contains("relajación") || type.contains("relax"):
            return .mint
        case let type where type.contains("cultural") || type.contains("cultura"):
            return .brown
        default:
            return .accentColor
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Trip info header (fechas, destino, días restantes)
                tripInfoHeader
                
                // Custom Segmented Control
                segmentedControl
                
                // Content for selected segment
                switch selectedSegment {
                case .checkList:
                    ChecklistContentView(trip: trip)
                case .timeline:
                    TimelineView(trip: trip)
                case .shop:
                    ShopView(trip: trip)
                case .docs:
                    DocumentosView(trip: trip)
                case .tips:
                    TipsView(trip: trip)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var segmentedControl: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(TripDashboardSegment.allCases) { segment in
                    segmentButton(for: segment)
                }
            }
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            Divider()
        }
    }
    
    private func segmentButton(for segment: TripDashboardSegment) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedSegment = segment
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: segment.icon)
                    .font(.caption)
                Text(segment.title)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundColor(selectedSegment == segment ? .white : .primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                selectedSegment == segment ? themeColor : Color.clear
            )
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Trip Info Header
    private var tripInfoHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Título con ícono a la izquierda
            HStack(spacing: 8) {
                Image(systemName: trip.type.icon)
                    .foregroundColor(themeColor)
                    .font(.title2)
                
                Text(trip.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            
            // Fechas + Días restantes en la misma línea
            HStack(spacing: 8) {
                Text(trip.formattedDateRange)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                // Días restantes en badge/cápsula
                if trip.daysRemaining > 0 {
                    Text("Faltan \(trip.daysRemaining) días")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.orange)
                        .cornerRadius(10)
                } else if trip.daysRemaining == 0 {
                    Text("Hoy")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.green)
                        .cornerRadius(10)
                } else {
                    Text("En curso")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                
                Spacer()
            }
            
            // Destino con icono de localización debajo
            HStack(spacing: 4) {
                Image(systemName: "location.fill")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(trip.destination)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }
}

// MARK: - ChecklistContentView
struct ChecklistContentView: View {
    let trip: Trip
    @StateObject private var dataStore = DataStore.shared
    @State private var showingAddItem = false
    @State private var editingItem: ChecklistItem?
    @State private var addingSubItemTo: ChecklistItem?
    @State private var selectedCategory: ChecklistCategory?
    
    private var groupedItems: [ChecklistCategory: [ChecklistItem]] {
        Dictionary(grouping: trip.checklist, by: \.category)
    }
    
    private var themeColor: Color {
        switch trip.type.rawValue.lowercased() {
        case let type where type.contains("vacaciones") || type.contains("vacation"):
            return .orange
        case let type where type.contains("romántico") || type.contains("romantic"):
            return .red
        case let type where type.contains("negocios") || type.contains("business") || type.contains("conferencia"):
            return .blue
        case let type where type.contains("familia") || type.contains("family"):
            return .green
        case let type where type.contains("aventura") || type.contains("adventure"):
            return .purple
        case let type where type.contains("relajación") || type.contains("relax"):
            return .mint
        case let type where type.contains("cultural") || type.contains("cultura"):
            return .brown
        default:
            return .accentColor
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Fixed header with progress
            VStack(spacing: 8) {
                progressHeader
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            
            // Scrollable content
            ScrollView {
                LazyVStack(spacing: 12) {
                    // Checklist sections
                    ForEach(ChecklistCategory.allCases, id: \.self) { category in
                        if let items = groupedItems[category], !items.isEmpty {
                            ChecklistSection(
                                category: category,
                                items: items,
                                onToggle: toggleItem,
                                onEdit: editItem,
                                onDelete: deleteItem,
                                onAddItem: addItemToCategory,
                                onAddSubItem: addSubItem,
                                onToggleSubItem: toggleSubItem
                            )
                            .padding(.horizontal)
                        }
                    }
                
                    // Add item button
                    Button {
                        showingAddItem = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Agregar Item")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor.opacity(0.1))
                        .foregroundColor(Color.accentColor)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                }
            }
        }
        .sheet(isPresented: $showingAddItem) {
            if let category = selectedCategory {
                AddChecklistItemView(trip: trip, preselectedCategory: category)
            } else {
                AddChecklistItemView(trip: trip)
            }
        }
        .sheet(item: $editingItem) { item in
            EditChecklistItemView(trip: trip, item: item)
        }
        .sheet(item: $addingSubItemTo) { item in
            AddSubItemView(trip: trip, parentItem: item)
        }
    }
    
    private var progressHeader: some View {
        HStack(spacing: 8) {
            Text("Progreso del Check-list")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(Int(trip.checklistProgress * 100))%")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(progressColor)
            
            let completedItems = trip.checklist.filter { $0.isCompleted }.count
            Text("\(completedItems) de \(trip.checklist.count) items")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
    
    // Color del progreso según el porcentaje
    private var progressColor: Color {
        switch trip.checklistProgress {
        case 0.0..<0.3:
            return .red
        case 0.3..<0.7:
            return .orange
        case 0.7..<1.0:
            return Color(red: 0.6, green: 0.8, blue: 0.2) // Verde claro
        default:
            return .green // Verde completo
        }
    }
    
    
    private func toggleItem(_ item: ChecklistItem) {
        var updatedTrip = trip
        if let index = updatedTrip.checklist.firstIndex(where: { $0.id == item.id }) {
            updatedTrip.checklist[index].isCompleted.toggle()
            dataStore.updateTrip(updatedTrip)
        }
    }
    
    private func editItem(_ item: ChecklistItem) {
        editingItem = item
    }
    
    private func deleteItem(_ item: ChecklistItem) {
        var updatedTrip = trip
        updatedTrip.checklist.removeAll { $0.id == item.id }
        dataStore.updateTrip(updatedTrip)
    }
    
    private func addItemToCategory(_ category: ChecklistCategory) {
        selectedCategory = category
        showingAddItem = true
    }
    
    private func addSubItem(_ item: ChecklistItem) {
        addingSubItemTo = item
    }
    
    private func toggleSubItem(_ item: ChecklistItem, _ subItem: ChecklistSubItem) {
        var updatedTrip = trip
        if let itemIndex = updatedTrip.checklist.firstIndex(where: { $0.id == item.id }),
           let subItemIndex = updatedTrip.checklist[itemIndex].subItems.firstIndex(where: { $0.id == subItem.id }) {
            updatedTrip.checklist[itemIndex].subItems[subItemIndex].isCompleted.toggle()
            dataStore.updateTrip(updatedTrip)
        }
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    TripDashboardView(trip: sampleTrip)
}
