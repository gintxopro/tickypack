//
//  ChecklistView.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import SwiftUI

struct ChecklistView: View {
    @State private var trip: Trip
    @StateObject private var dataStore = DataStore.shared
    @State private var showingAddItem = false
    @Environment(\.dismiss) private var dismiss
    
    init(trip: Trip) {
        _trip = State(initialValue: trip)
    }
    
    private var groupedItems: [ChecklistCategory: [ChecklistItem]] {
        Dictionary(grouping: trip.checklist, by: \.category)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // Header with progress
                    VStack(spacing: 16) {
                        progressHeader
                        tripInfo
                    }
                    .padding(.horizontal)
                    
                    // Checklist sections
                    ForEach(ChecklistCategory.allCases, id: \.self) { category in
                        if let items = groupedItems[category], !items.isEmpty {
                            ChecklistSection(
                                category: category,
                                items: items,
                                onToggle: toggleItem,
                                onEdit: { _ in },
                                onDelete: { _ in },
                                onAddItem: { _ in },
                                onAddSubItem: { _ in },
                                onToggleSubItem: { _, _ in }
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
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("\(trip.name)")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Volver") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddChecklistItemView(trip: trip)
        }
    }
    
    private var progressHeader: some View {
        VStack(spacing: 12) {
            CircularProgressView(
                progress: trip.checklistProgress,
                size: 80,
                lineWidth: 8
            )
            
            VStack(spacing: 4) {
                Text("\(Int(trip.checklistProgress * 100))% Completado")
                    .font(.title2)
                    .fontWeight(.bold)
                
                let completedItems = trip.checklist.filter { $0.isCompleted }.count
                Text("\(completedItems) de \(trip.checklist.count) items")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical)
    }
    
    private var tripInfo: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(Color.accentColor)
                Text(trip.destination)
                    .fontWeight(.medium)
                Spacer()
                if trip.daysRemaining > 0 {
                    Text("\(trip.daysRemaining) días")
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.15))
                        .foregroundColor(.orange)
                        .cornerRadius(8)
                }
            }
            
            Text(trip.formattedDateRange)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func toggleItem(_ item: ChecklistItem) {
        if let index = trip.checklist.firstIndex(where: { $0.id == item.id }) {
            trip.checklist[index].isCompleted.toggle()
            dataStore.updateTrip(trip)
        }
    }
}

struct ChecklistSection: View {
    let category: ChecklistCategory
    let items: [ChecklistItem]
    let onToggle: (ChecklistItem) -> Void
    let onEdit: (ChecklistItem) -> Void
    let onDelete: (ChecklistItem) -> Void
    let onAddItem: (ChecklistCategory) -> Void
    let onAddSubItem: (ChecklistItem) -> Void
    let onToggleSubItem: (ChecklistItem, ChecklistSubItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Category header alineado con los checkboxes (sin icono)
            HStack(spacing: 10) {
                Text(category.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                let completedCount = items.filter { $0.isCompleted }.count
                Text("\(completedCount)/\(items.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Add item button
                Button {
                    onAddItem(category)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.caption)
                        .foregroundColor(.accentColor)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.bottom, 2)
            
            // Items
            LazyVStack(spacing: 4) {
                ForEach(items, id: \.id) { item in
                    ChecklistItemRow(
                        item: item,
                        onToggle: onToggle,
                        onEdit: onEdit,
                        onDelete: onDelete,
                        onAddSubItem: onAddSubItem,
                        onToggleSubItem: onToggleSubItem
                    )
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct ChecklistItemRow: View {
    let item: ChecklistItem
    let onToggle: (ChecklistItem) -> Void
    let onEdit: (ChecklistItem) -> Void
    let onDelete: (ChecklistItem) -> Void
    let onAddSubItem: (ChecklistItem) -> Void
    let onToggleSubItem: (ChecklistItem, ChecklistSubItem) -> Void
    
    @State private var showingSubItems = false
    @State private var dragOffset = CGSize.zero
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Main item
            mainItemView
            
            // Sub-items (expandable)
            if item.hasSubItems && showingSubItems {
                subItemsView
            }
        }
        .offset(dragOffset)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation
                }
                .onEnded { value in
                    withAnimation {
                        dragOffset = .zero
                    }
                }
        )
    }
    
    private var mainItemView: some View {
        HStack(spacing: 10) {
            // Checkbox
            Button {
                onToggle(item)
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundColor(item.isCompleted ? .green : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Content
            VStack(alignment: .leading, spacing: 1) {
                HStack {
                    Text(item.name)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .strikethrough(item.isCompleted)
                    
                    if item.isEssential {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                    
                    // Wallet icon for compatible items
                    if item.canAddToWallet {
                        Button {
                            // Future: Add to Apple Wallet functionality
                            print("Add to Wallet: \(item.name)")
                        } label: {
                            Image(systemName: "wallet.pass.fill")
                                .font(.caption2)
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help("Agregar a Wallet")
                    }
                    
                    if item.hasSubItems {
                        Image(systemName: "list.bullet")
                            .font(.caption2)
                            .foregroundColor(.blue)
                        
                        Text("\(item.subItems.filter { $0.isCompleted }.count)/\(item.subItems.count)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                if !item.notes.isEmpty {
                    Text(item.notes)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Discrete action buttons
            HStack(spacing: 8) {
                // Edit button
                Button {
                    onEdit(item)
                } label: {
                    Image(systemName: "pencil")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Delete button
                Button {
                    onDelete(item)
                } label: {
                    Image(systemName: "trash")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Sub-list button (only if no sub-items exist)
                if !item.hasSubItems {
                    Button {
                        onAddSubItem(item)
                    } label: {
                        Image(systemName: "plus.circle")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            // Expand/collapse button for sub-items
            if item.hasSubItems {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showingSubItems.toggle()
                    }
                } label: {
                    Image(systemName: showingSubItems ? "chevron.down" : "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .onTapGesture {
            if !item.hasSubItems {
                onToggle(item)
            }
        }
    }
    
    private var subItemsView: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(item.subItems) { subItem in
                HStack(spacing: 8) {
                    Rectangle()
                        .frame(width: 2, height: 20)
                        .foregroundColor(.secondary.opacity(0.3))
                    
                    Button {
                        onToggleSubItem(item, subItem)
                    } label: {
                        Image(systemName: subItem.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundColor(subItem.isCompleted ? .green : .gray)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Text(subItem.name)
                        .font(.caption)
                        .foregroundColor(.primary)
                        .strikethrough(subItem.isCompleted)
                    
                    Spacer()
                }
                .padding(.leading, 20)
            }
        }
    }
}

struct CircularProgressView: View {
    let progress: Double
    let size: CGFloat
    let lineWidth: CGFloat
    
    private var progressColor: Color {
        switch progress {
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
    
    private var progressGradient: LinearGradient {
        switch progress {
        case 0.0..<0.3:
            return LinearGradient(
                colors: [Color.red.opacity(0.8), Color.red],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case 0.3..<0.7:
            return LinearGradient(
                colors: [Color.orange.opacity(0.8), Color.orange],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case 0.7..<1.0:
            return LinearGradient(
                colors: [Color(red: 0.6, green: 0.8, blue: 0.2), Color.green.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        default:
            return LinearGradient(
                colors: [Color.green, Color(red: 0.2, green: 0.8, blue: 0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    // Cálculo adaptativo del tamaño de fuente
    private var adaptiveFontSize: CGFloat {
        let innerDiameter = size - (lineWidth * 2) - 4 // 4 puntos de padding interno
        let percentValue = Int(progress * 100)
        let digitCount = percentValue == 100 ? 3 : (percentValue >= 10 ? 2 : 1)
        
        // Ratios base según número de dígitos
        let baseRatio: CGFloat = {
            switch digitCount {
            case 1, 2: return 0.34
            case 3: return 0.28
            default: return 0.25
            }
        }()
        
        let calculatedSize = innerDiameter * baseRatio
        return max(8, min(calculatedSize, 20)) // Límites mín/máx
    }
    
    // Determinar si mostrar el símbolo % según el tamaño
    private var shouldShowPercentSymbol: Bool {
        return size >= 28 // Ocultar % si el diámetro es muy pequeño
    }
    
    var body: some View {
        ZStack {
            // Círculo de fondo
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: lineWidth)
            
            // Círculo de progreso
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    progressGradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            // Texto adaptativo
            HStack(spacing: 1) {
                Text("\(Int(progress * 100))")
                    .font(.system(size: adaptiveFontSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                
                if shouldShowPercentSymbol {
                    Text("%")
                        .font(.system(size: adaptiveFontSize * 0.75, weight: .bold, design: .rounded))
                }
            }
            .foregroundColor(progressColor)
            .lineLimit(1)
            .allowsTightening(true)
            .minimumScaleFactor(0.6)
        }
        .frame(width: size, height: size)
        .animation(.easeInOut(duration: 0.5), value: progress)
        .accessibilityLabel("Progreso")
        .accessibilityValue("\(Int(progress * 100)) por ciento")
    }
}

#Preview("CircularProgressView Tests") {
    ScrollView {
        VStack(spacing: 20) {
            Text("Pruebas de CircularProgressView")
                .font(.title2)
                .fontWeight(.bold)
                .padding()
            
            // Test con diferentes tamaños y valores
            let testValues = [0.03, 0.09, 0.10, 0.32, 0.58, 0.99, 1.0]
            let testSizes: [CGFloat] = [24, 28, 32, 40, 48, 56, 64]
            
            ForEach(testSizes, id: \.self) { size in
                VStack(spacing: 8) {
                    Text("Tamaño: \(Int(size))")
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 12) {
                        ForEach(testValues, id: \.self) { value in
                            VStack(spacing: 4) {
                                CircularProgressView(
                                    progress: value,
                                    size: size,
                                    lineWidth: max(2, size * 0.08)
                                )
                                
                                Text("\(Int(value * 100))%")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Divider()
            }
        }
    }
}
