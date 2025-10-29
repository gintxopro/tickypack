//
//  TipsView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct TipsView: View {
    let trip: Trip
    @StateObject private var dataStore = DataStore.shared
    @State private var selectedSection: TipsSection = .presetLists
    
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
    
    private var destination: Destination? {
        dataStore.destinations.first { $0.name.lowercased().contains(trip.destination.lowercased()) || 
                                      $0.country.lowercased().contains(trip.destination.lowercased()) }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Segmented control personalizado
            sectionSelector
            
            // Contenido según sección seleccionada
            ScrollView {
                VStack(spacing: 16) {
                    switch selectedSection {
                    case .presetLists:
                        PresetChecklistsSection(trip: trip, themeColor: themeColor)
                    case .destinationInfo:
                        EnhancedDestinationInfoSectionV2(trip: trip, destination: destination, themeColor: themeColor)
                    }
                }
                .padding(.top)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
    }
    
    private var sectionSelector: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(TipsSection.allCases) { section in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedSection = section
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: section.icon)
                                .font(.body)
                            Text(section.title)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(selectedSection == section ? .white : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedSection == section ? themeColor : Color.clear
                        )
                        .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            Divider()
        }
    }
}

// MARK: - Enum para secciones de Tips
enum TipsSection: String, CaseIterable, Identifiable {
    case presetLists = "LISTAS"
    case destinationInfo = "DESTINO"
    
    var id: String { self.rawValue }
    
    var title: String {
        switch self {
        case .presetLists: return "Listas Sugeridas"
        case .destinationInfo: return "Info del Destino"
        }
    }
    
    var icon: String {
        switch self {
        case .presetLists: return "list.clipboard.fill"
        case .destinationInfo: return "globe.americas.fill"
        }
    }
}











// MARK: - Sección de Listas Predefinidas
struct PresetChecklistsSection: View {
    let trip: Trip
    let themeColor: Color
    @StateObject private var dataStore = DataStore.shared
    private let presetProvider = PresetChecklistProvider.shared
    
    private var recommendedPresets: [PresetChecklist] {
        let allPresets = presetProvider.getAllPresetLists()
        let forTripType = presetProvider.getPresetLists(for: trip.type)
        
        // Primero las recomendadas para el tipo de viaje, luego las demás
        var result = forTripType
        let remaining = allPresets.filter { preset in
            !forTripType.contains { $0.id == preset.id }
        }
        result.append(contentsOf: remaining)
        
        return result
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                Image(systemName: "list.clipboard.fill")
                    .foregroundColor(themeColor)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Listas Completas")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Agrega listas completas con un solo toque")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Lista de preset checklists
            LazyVStack(spacing: 16) {
                ForEach(recommendedPresets) { preset in
                    PresetChecklistCard(
                        preset: preset,
                        trip: trip,
                        themeColor: themeColor,
                        isRecommended: presetProvider.getPresetLists(for: trip.type).contains { $0.id == preset.id }
                    )
                }
            }
        }
    }
}

// MARK: - Tarjeta de Lista Predefinida
struct PresetChecklistCard: View {
    let preset: PresetChecklist
    let trip: Trip
    let themeColor: Color
    let isRecommended: Bool
    @StateObject private var dataStore = DataStore.shared
    @State private var showingPreview = false
    @State private var isAdding = false
    @State private var isAdded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header con título y recomendación
            HStack {
                // Icono y título
                HStack(spacing: 12) {
                    Image(systemName: preset.icon)
                        .foregroundColor(Color(preset.category.color))
                        .font(.title2)
                        .frame(width: 32, height: 32)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(preset.title)
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            if isRecommended {
                                Text("RECOMENDADO")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(themeColor)
                                    .cornerRadius(8)
                            }
                        }
                        
                        Text(preset.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                // Difficulty badge
                HStack(spacing: 4) {
                    Image(systemName: preset.difficulty.icon)
                        .font(.caption)
                    Text(preset.difficulty.rawValue)
                        .font(.caption2)
                        .fontWeight(.medium)
                }
                .foregroundColor(Color(preset.difficulty.color))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(preset.difficulty.color).opacity(0.15))
                .cornerRadius(8)
            }
            
            // Stats de la lista
            HStack(spacing: 20) {
                StatItem(icon: "list.number", value: "\(preset.itemCount)", label: "items")
                StatItem(icon: "star.fill", value: "\(preset.essentialItemsCount)", label: "esenciales")
                StatItem(icon: "clock", value: preset.formattedPackingTime, label: "tiempo")
            }
            
            // Preview de algunos items
            VStack(alignment: .leading, spacing: 8) {
                Text("Vista previa:")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 4) {
                    ForEach(Array(preset.items.prefix(4))) { item in
                        HStack(spacing: 6) {
                            Image(systemName: item.category.icon)
                                .font(.caption2)
                                .foregroundColor(Color(item.category.color))
                            
                            Text(item.name)
                                .font(.caption)
                                .lineLimit(1)
                            
                            if item.isEssential {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 6))
                                    .foregroundColor(.orange)
                            }
                            
                            Spacer()
                        }
                    }
                    
                    if preset.items.count > 4 {
                        HStack {
                            Text("+\(preset.items.count - 4) más")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    }
                }
            }
            .padding(.top, 4)
            
            // Botones de acción
            HStack(spacing: 12) {
                Button {
                    showingPreview = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "eye")
                        Text("Ver completa")
                    }
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                
                Button {
                    addPresetToTrip()
                } label: {
                    HStack(spacing: 6) {
                        if isAdding {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else if isAdded {
                            Image(systemName: "checkmark")
                        } else {
                            Image(systemName: "plus")
                        }
                        Text(isAdded ? "Agregada" : "Agregar lista")
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(isAdded ? .green : themeColor)
                    .cornerRadius(8)
                }
                .disabled(isAdding || isAdded)
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isRecommended ? themeColor.opacity(0.5) : Color.clear, lineWidth: 1)
        )
        .sheet(isPresented: $showingPreview) {
            PresetChecklistPreviewSheet(
                preset: preset,
                trip: trip,
                themeColor: themeColor,
                onAdd: { addPresetToTrip() }
            )
        }
        .onAppear {
            checkIfAlreadyAdded()
        }
    }
    
    private func checkIfAlreadyAdded() {
        // Check if any items from this preset are already in the trip checklist
        let presetItemNames = Set(preset.items.map { $0.name.lowercased() })
        let tripItemNames = Set(trip.checklist.map { $0.name.lowercased() })
        
        // If more than 50% of the preset items are already added, consider it added
        let intersection = presetItemNames.intersection(tripItemNames)
        isAdded = Double(intersection.count) / Double(presetItemNames.count) > 0.5
    }
    
    private func addPresetToTrip() {
        guard !isAdding && !isAdded else { return }
        
        isAdding = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            var updatedTrip = trip
            
            // Convert preset items to checklist items and add them
            for presetItem in preset.items {
                // Only add if not already in checklist
                if !updatedTrip.checklist.contains(where: { $0.name.lowercased() == presetItem.name.lowercased() }) {
                    let checklistItem = presetItem.toChecklistItem()
                    updatedTrip.checklist.append(checklistItem)
                }
            }
            
            dataStore.updateTrip(updatedTrip)
            
            withAnimation {
                isAdding = false
                isAdded = true
            }
        }
    }
}

// MARK: - Vista de estadística
struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.caption)
                    .fontWeight(.semibold)
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Modal de Preview de Lista Completa
struct PresetChecklistPreviewSheet: View {
    let preset: PresetChecklist
    let trip: Trip
    let themeColor: Color
    let onAdd: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: preset.icon)
                                .foregroundColor(Color(preset.category.color))
                                .font(.title)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text(preset.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        // Stats
                        HStack(spacing: 20) {
                            StatItem(icon: "list.number", value: "\(preset.itemCount)", label: "items")
                            StatItem(icon: "star.fill", value: "\(preset.essentialItemsCount)", label: "esenciales")
                            StatItem(icon: "clock", value: preset.formattedPackingTime, label: "tiempo")
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: preset.difficulty.icon)
                                    .font(.caption)
                                Text(preset.difficulty.rawValue)
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(Color(preset.difficulty.color))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(preset.difficulty.color).opacity(0.15))
                            .cornerRadius(8)
                        }
                    }
                    
                    // Items agrupados por categoría
                    let groupedItems = Dictionary(grouping: preset.items, by: { $0.category })
                    
                    ForEach(groupedItems.keys.sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { category in
                        PresetCategorySection(
                            category: category,
                            items: groupedItems[category] ?? [],
                            themeColor: themeColor
                        )
                    }
                    
                    // Bottom padding
                    Color.clear.frame(height: 100)
                }
                .padding()
            }
            .navigationTitle("Vista Previa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        onAdd()
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("Agregar")
                        }
                        .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(themeColor)
                }
            }
        }
    }
}

// MARK: - Sección de Categoría en Preview
struct PresetCategorySection: View {
    let category: ChecklistCategory
    let items: [PresetChecklistItem]
    let themeColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header de categoría
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(Color(category.color))
                
                Text(category.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(items.count) items")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Items de la categoría
            LazyVStack(spacing: 8) {
                ForEach(items) { item in
                    PresetItemRow(
                        item: item,
                        themeColor: themeColor
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Fila de item en preview
struct PresetItemRow: View {
    let item: PresetChecklistItem
    let themeColor: Color
    
    var body: some View {
        HStack(spacing: 12) {
            // Icono de esencial
            Image(systemName: item.isEssential ? "star.fill" : "circle")
                .foregroundColor(item.isEssential ? .orange : .secondary)
                .font(.subheadline)
            
            // Contenido del item
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if !item.notes.isEmpty {
                    Text(item.notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                if let tips = item.tips, !tips.isEmpty {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                        Text(tips)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Sección de Información del Destino Mejorada
struct EnhancedDestinationInfoSection: View {
    let trip: Trip
    let destination: Destination?
    let themeColor: Color
    private let wikipediaService = WikipediaService.shared
    @State private var wikipediaPage: WikipediaPage?
    @State private var isLoadingWikipedia = false
    @State private var expandedTip: UUID?
    
    private var destinationTips: [DestinationTip] {
        return wikipediaService.getDestinationTips(for: trip.destination, climate: destination?.climate)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                Image(systemName: "globe.americas.fill")
                    .foregroundColor(themeColor)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Info de \(trip.destination)")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Consejos y datos del destino")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Sección de consejos destacados
            DestinationTipsSection(
                tips: destinationTips,
                themeColor: themeColor,
                expandedTip: $expandedTip
            )
            
            // Información de Wikipedia
            WikipediaSection(
                trip: trip,
                wikipediaPage: wikipediaPage,
                isLoading: isLoadingWikipedia,
                themeColor: themeColor
            )
        }
        .onAppear {
            loadWikipediaInfo()
        }
    }
    
    private func loadWikipediaInfo() {
        guard wikipediaPage == nil && !isLoadingWikipedia else { return }
        
        isLoadingWikipedia = true
        
        Task {
            do {
                let page = try await wikipediaService.searchDestination(query: trip.destination)
                await MainActor.run {
                    self.wikipediaPage = page
                    self.isLoadingWikipedia = false
                }
            } catch {
                await MainActor.run {
                    self.isLoadingWikipedia = false
                }
            }
        }
    }
}

// MARK: - Sección de Consejos del Destino
struct DestinationTipsSection: View {
    let tips: [DestinationTip]
    let themeColor: Color
    @Binding var expandedTip: UUID?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header de consejos
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                
                Text("Consejos Importantes")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            // Tips agrupados por prioridad
            let groupedTips = Dictionary(grouping: tips, by: { $0.priority })
            let sortedPriorities = TipPriority.allCases.reversed() // De critical a low
            
            ForEach(sortedPriorities, id: \.self) { priority in
                if let priorityTips = groupedTips[priority], !priorityTips.isEmpty {
                    TipPrioritySection(
                        priority: priority,
                        tips: priorityTips,
                        themeColor: themeColor,
                        expandedTip: $expandedTip
                    )
                }
            }
        }
    }
}

// MARK: - Sección por Prioridad de Tips
struct TipPrioritySection: View {
    let priority: TipPriority
    let tips: [DestinationTip]
    let themeColor: Color
    @Binding var expandedTip: UUID?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header de prioridad
            HStack {
                Image(systemName: priority.icon)
                    .foregroundColor(Color(priority.color))
                    .font(.subheadline)
                
                Text(priorityTitle)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(priority.color))
                
                Spacer()
            }
            
            // Tips de esta prioridad
            LazyVStack(spacing: 8) {
                ForEach(tips.prefix(priority == .critical ? 10 : 3)) { tip in
                    DestinationTipCard(
                        tip: tip,
                        isExpanded: expandedTip == tip.id,
                        themeColor: themeColor
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            expandedTip = expandedTip == tip.id ? nil : tip.id
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(priority.color).opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(priority.color).opacity(0.2), lineWidth: 1)
        )
    }
    
    private var priorityTitle: String {
        switch priority {
        case .critical: return "Crítico"
        case .high: return "Alta prioridad"
        case .medium: return "Recomendado"
        case .low: return "Útil"
        }
    }
}

// MARK: - Tarjeta de Consejo
struct DestinationTipCard: View {
    let tip: DestinationTip
    let isExpanded: Bool
    let themeColor: Color
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    // Icono de categoría
                    Image(systemName: tip.icon)
                        .foregroundColor(Color(tip.category.color))
                        .font(.subheadline)
                        .frame(width: 20)
                    
                    // Título
                    Text(tip.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                    
                    // Indicador de expansión
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                
                // Descripción expandible
                if isExpanded {
                    Text(tip.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 28)
                        .transition(.opacity.combined(with: .slide))
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Sección de Wikipedia
struct WikipediaSection: View {
    let trip: Trip
    let wikipediaPage: WikipediaPage?
    let isLoading: Bool
    let themeColor: Color
    @State private var showingFullArticle = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(themeColor)
                
                Text("Aprende sobre \(trip.destination)")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                // Wikipedia logo/link
                Image(systemName: "globe")
                    .foregroundColor(.secondary)
                    .font(.subheadline)
            }
            
            if isLoading {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Cargando información...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 20)
            } else if let page = wikipediaPage {
                WikipediaContentView(
                    page: page,
                    themeColor: themeColor,
                    showingFullArticle: $showingFullArticle
                )
            } else {
                // No info available
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Text("No se pudo cargar información de Wikipedia")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Text("Intenta buscar información sobre \(trip.destination) en tu navegador")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 20)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Vista de Contenido de Wikipedia
struct WikipediaContentView: View {
    let page: WikipediaPage
    let themeColor: Color
    @Binding var showingFullArticle: Bool
    
    private var previewText: String {
        guard let extract = page.extract else { return "No hay información disponible." }
        return extract.count > 300 ? String(extract.prefix(300)) + "..." : extract
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Título del artículo
            if let title = page.title {
                Text(title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(themeColor)
            }
            
            // Preview del texto
            Text(previewText)
                .font(.subheadline)
                .foregroundColor(.primary)
                .lineLimit(showingFullArticle ? nil : 6)
            
            // Botón para leer más
            if let extract = page.extract, extract.count > 300 {
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showingFullArticle.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(showingFullArticle ? "Leer menos" : "Leer más")
                        Image(systemName: showingFullArticle ? "chevron.up" : "chevron.down")
                            .font(.caption)
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(themeColor)
                }
            }
            
            // Créditos de Wikipedia
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text("Información de Wikipedia")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding(.top, 4)
        }
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    TipsView(trip: sampleTrip)
}
