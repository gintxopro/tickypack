//
//  EnhancedDestinationComponents.swift
//  tickypack
//
//  Created by LURLAB on 21/10/25.
//

import SwiftUI
import MapKit
import SafariServices

// MARK: - Enhanced Destination Info Section
struct EnhancedDestinationInfoSectionV2: View {
    let trip: Trip
    let destination: Destination?
    let themeColor: Color
    
    @StateObject private var wikipediaService = WikipediaService.shared
    @State private var wikipediaPage: WikipediaPage?
    @State private var isLoadingWikipedia = false
    @State private var expandedTipCategories: Set<TipCategory> = []
    @State private var selectedWikipediaLanguage: SupportedLanguage = .spanish
    @State private var showingInsuranceDetails = false
    @State private var showingSafariView = false
    @State private var insuranceBrowserURL: URL?
    
    // Scroll anchors for smooth navigation
    @State private var scrollProxy: Any?
    
    private var destinationTips: [DestinationTip] {
        return wikipediaService.getDestinationTips(for: trip.destination, climate: destination?.climate)
    }
    
    private var groupedTips: [TipCategory: [DestinationTip]] {
        Dictionary(grouping: destinationTips, by: { $0.category })
    }
    
    private var travelInsurance: TravelInsuranceRecommendation? {
        return wikipediaService.getTravelInsuranceRecommendation(for: trip.destination)
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    // Header
                    destinationHeader
                    
                    // Travel Insurance Card (prominent placement)
                    if let insurance = travelInsurance {
                        TravelInsuranceCard(
                            insurance: insurance,
                            themeColor: themeColor,
                            onTap: {
                                handleInsuranceTap(insurance)
                            }
                        )
                        .id("insurance")
                    }
                    
                    // Collapsible Travel Tips Sections
                    CollapsibleTipsSection(
                        groupedTips: groupedTips,
                        expandedCategories: $expandedTipCategories,
                        themeColor: themeColor
                    )
                    .id("tips")
                    
                    // Enhanced Wikipedia Section with Language Picker
                    EnhancedWikipediaSection(
                        trip: trip,
                        wikipediaPage: wikipediaPage,
                        isLoading: isLoadingWikipedia,
                        selectedLanguage: $selectedWikipediaLanguage,
                        themeColor: themeColor
                    )
                    .id("wikipedia")
                    
                    // Map Section (if destination has coordinates)
                    if let destination = destination,
                       let mapInfo = getMapInfo(for: destination) {
                        DestinationMapSection(
                            mapInfo: mapInfo,
                            themeColor: themeColor
                        )
                        .id("map")
                    }
                    
                    // Bottom padding for better scrolling
                    Color.clear.frame(height: 20)
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .onAppear {
                setupInitialState()
                loadWikipediaInfo()
            }
            .sheet(isPresented: $showingSafariView) {
                if let url = insuranceBrowserURL {
                    SafariView(url: url)
                }
            }
        }
    }
    
    private var destinationHeader: some View {
        HStack {
            Image(systemName: "globe.americas.fill")
                .foregroundColor(themeColor)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Información de \(trip.destination)")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Todo lo que necesitas saber")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Quick navigation menu
            Menu {
                Button("Consejos", action: { scrollToSection("tips") })
                Button("Seguro", action: { scrollToSection("insurance") })
                Button("Wikipedia", action: { scrollToSection("wikipedia") })
                if destination != nil {
                    Button("Mapa", action: { scrollToSection("map") })
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundColor(themeColor)
                    .font(.title3)
            }
        }
    }
    
    private func setupInitialState() {
        // Expand critical priority tips by default
        let criticalCategories = destinationTips
            .filter { $0.priority == .critical }
            .map { $0.category }
        expandedTipCategories = Set(criticalCategories)
        
        // Set initial language based on app preference
        selectedWikipediaLanguage = wikipediaService.selectedLanguage
    }
    
    private func loadWikipediaInfo() {
        guard wikipediaPage == nil && !isLoadingWikipedia else { return }
        
        isLoadingWikipedia = true
        
        Task {
            do {
                let page = try await wikipediaService.searchDestination(
                    query: trip.destination,
                    language: selectedWikipediaLanguage
                )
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
    
    private func reloadWikipediaForLanguage(_ language: SupportedLanguage) {
        selectedWikipediaLanguage = language
        wikipediaPage = nil
        isLoadingWikipedia = false
        loadWikipediaInfo()
    }
    
    private func handleInsuranceTap(_ insurance: TravelInsuranceRecommendation) {
        if let url = URL(string: insurance.deepLinkURL) {
            insuranceBrowserURL = url
            showingSafariView = true
        }
        
        // Analytics tracking would go here
        print("Insurance card tapped for destination: \(trip.destination)")
    }
    
    private func scrollToSection(_ sectionId: String) {
        // This would work with ScrollViewReader
        print("Scrolling to section: \(sectionId)")
    }
    
    private func getMapInfo(for destination: Destination) -> DestinationMapInfo? {
        // This would typically come from a service or the destination data
        // For demo purposes, providing sample data for common destinations
        let sampleCoordinates: [String: (Double, Double)] = [
            "París": (48.8566, 2.3522),
            "Madrid": (40.4168, -3.7038),
            "Barcelona": (41.3851, 2.1734),
            "London": (51.5074, -0.1278),
            "Roma": (41.9028, 12.4964),
            "New York": (40.7128, -74.0060)
        ]
        
        if let coord = sampleCoordinates[destination.name] {
            return DestinationMapInfo(
                coordinate: MapCoordinate(latitude: coord.0, longitude: coord.1),
                defaultSpan: MapSpan(latitudeDelta: 0.05, longitudeDelta: 0.05),
                featuredPOIs: getSamplePOIs(for: destination.name, coordinate: coord),
                wikiDataQID: nil
            )
        }
        
        return nil
    }
    
    private func getSamplePOIs(for destination: String, coordinate: (Double, Double)) -> [PointOfInterest] {
        // Sample POIs - in a real app this would come from a backend service
        switch destination {
        case "París":
            return [
                PointOfInterest(
                    name: "Torre Eiffel",
                    coordinate: MapCoordinate(latitude: 48.8584, longitude: 2.2945),
                    category: .monument,
                    description: "Icónico símbolo de París",
                    imageURL: nil,
                    rating: 4.6,
                    isRecommended: true
                ),
                PointOfInterest(
                    name: "Museo del Louvre",
                    coordinate: MapCoordinate(latitude: 48.8606, longitude: 2.3376),
                    category: .museum,
                    description: "El museo más visitado del mundo",
                    imageURL: nil,
                    rating: 4.5,
                    isRecommended: true
                )
            ]
        default:
            return []
        }
    }
}

// MARK: - Collapsible Tips Section
struct CollapsibleTipsSection: View {
    let groupedTips: [TipCategory: [DestinationTip]]
    @Binding var expandedCategories: Set<TipCategory>
    let themeColor: Color
    
    // Persist expanded state using UserDefaults
    @AppStorage("expandedTipCategories") private var persistedExpandedCategories: Data = Data()
    
    private var sortedCategories: [TipCategory] {
        // Sort by priority: health, safety, then others alphabetically
        return groupedTips.keys.sorted { cat1, cat2 in
            let priority1 = categoryPriority(cat1)
            let priority2 = categoryPriority(cat2)
            
            if priority1 != priority2 {
                return priority1 < priority2
            }
            return cat1.rawValue < cat2.rawValue
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section Header
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Consejos Importantes")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Text("Toca para expandir cada sección")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Expand/Collapse all button
                Button {
                    toggleAllSections()
                } label: {
                    Text(allExpanded ? "Contraer todo" : "Expandir todo")
                        .font(.caption)
                        .foregroundColor(themeColor)
                }
            }
            
            // Collapsible sections
            ForEach(sortedCategories, id: \.self) { category in
                if let tips = groupedTips[category] {
                    CollapsibleTipCategorySection(
                        category: category,
                        tips: tips,
                        isExpanded: expandedCategories.contains(category),
                        themeColor: themeColor
                    ) {
                        toggleCategory(category)
                    }
                }
            }
        }
        .onAppear {
            loadPersistedState()
        }
        .onChange(of: expandedCategories) { _ in
            savePersistedState()
        }
    }
    
    private var allExpanded: Bool {
        expandedCategories.count == groupedTips.keys.count
    }
    
    private func categoryPriority(_ category: TipCategory) -> Int {
        switch category {
        case .health: return 0
        case .safety: return 1
        case .climate: return 2
        case .transportation: return 3
        case .culture: return 4
        case .communication: return 5
        }
    }
    
    private func toggleCategory(_ category: TipCategory) {
        withAnimation(.easeInOut(duration: 0.3)) {
            if expandedCategories.contains(category) {
                expandedCategories.remove(category)
            } else {
                expandedCategories.insert(category)
            }
        }
    }
    
    private func toggleAllSections() {
        withAnimation(.easeInOut(duration: 0.4)) {
            if allExpanded {
                expandedCategories.removeAll()
            } else {
                expandedCategories = Set(groupedTips.keys)
            }
        }
    }
    
    private func loadPersistedState() {
        if let decoded = try? JSONDecoder().decode(Set<TipCategory>.self, from: persistedExpandedCategories) {
            expandedCategories = decoded
        }
    }
    
    private func savePersistedState() {
        if let encoded = try? JSONEncoder().encode(expandedCategories) {
            persistedExpandedCategories = encoded
        }
    }
}

// MARK: - Individual Collapsible Category Section
struct CollapsibleTipCategorySection: View {
    let category: TipCategory
    let tips: [DestinationTip]
    let isExpanded: Bool
    let themeColor: Color
    let onToggle: () -> Void
    
    private var sortedTips: [DestinationTip] {
        return tips.sorted { $0.priority.rawValue > $1.priority.rawValue }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header button
            Button(action: onToggle) {
                HStack {
                    Image(systemName: category == .health ? "cross.case.fill" : 
                          category == .safety ? "shield.fill" : 
                          category == .climate ? "cloud.sun.fill" : 
                          category == .transportation ? "car.fill" :
                          category == .culture ? "building.columns.fill" : "person.2.fill")
                        .foregroundColor(Color(category.color))
                        .font(.title3)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(category.rawValue)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("\(tips.count) consejos")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding()
                .background(Color(category.color).opacity(0.08))
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Expandable content
            if isExpanded {
                LazyVStack(spacing: 8) {
                    ForEach(sortedTips.prefix(8)) { tip in // Limit to avoid overwhelming
                        CollapsibleTipRow(tip: tip, themeColor: themeColor)
                    }
                    
                    if tips.count > 8 {
                        Text("+ \(tips.count - 8) consejos más")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(Color(.systemGray6).opacity(0.3))
                .cornerRadius(12)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)),
                    removal: .opacity
                ))
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isExpanded ? Color(category.color).opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}

// MARK: - Individual Tip Row
struct CollapsibleTipRow: View {
    let tip: DestinationTip
    let themeColor: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Priority indicator
            Circle()
                .fill(Color(tip.priority.color))
                .frame(width: 8, height: 8)
                .padding(.top, 6)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(tip.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if tip.priority == .critical {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                
                Text(tip.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    EnhancedDestinationInfoSectionV2(
        trip: sampleTrip,
        destination: DataStore.shared.destinations.first,
        themeColor: .blue
    )
}