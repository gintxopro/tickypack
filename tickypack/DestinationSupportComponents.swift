//
//  DestinationSupportComponents.swift
//  tickypack
//
//  Created by LURLAB on 21/10/25.
//

import SwiftUI
import MapKit
import SafariServices

// MARK: - Travel Insurance Card
struct TravelInsuranceCard: View {
    let insurance: TravelInsuranceRecommendation
    let themeColor: Color
    let onTap: () -> Void
    
    @State private var showingDetails = false
    
    var body: some View {
        Button(action: {
            onTap()
            // Track analytics impression
            trackInsuranceImpression()
        }) {
            VStack(alignment: .leading, spacing: 16) {
                // Header with priority indicator
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: insurance.priority.icon)
                                .foregroundColor(Color(insurance.priority.color))
                                .font(.title3)
                            
                            Text(insurance.title)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                        }
                        
                        Text(insurance.subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // Recommended badge
                    Text("RECOMENDADO")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange)
                        .cornerRadius(8)
                }
                
                // Benefits list
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(insurance.benefits.prefix(3)), id: \.self) { benefit in
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                            
                            Text(benefit)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                    }
                }
                
                // Partner info and CTA
                HStack {
                    if let partnerName = insurance.partnerName {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Ofrecido por")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            
                            Text(partnerName)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Spacer()
                    
                    // CTA Button
                    HStack(spacing: 6) {
                        Text(insurance.ctaText)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(themeColor)
                    .cornerRadius(20)
                }
                
                // Disclaimer
                Text(insurance.disclaimer)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [
                        Color(insurance.priority.color).opacity(0.05),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(insurance.priority.color).opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func trackInsuranceImpression() {
        // Analytics tracking would go here
        print("Insurance card impression tracked")
    }
}

// MARK: - Enhanced Wikipedia Section with Language Picker
struct EnhancedWikipediaSection: View {
    let trip: Trip
    let wikipediaPage: WikipediaPage?
    let isLoading: Bool
    @Binding var selectedLanguage: SupportedLanguage
    let themeColor: Color
    
    @State private var showingFullArticle = false
    @State private var showingLanguagePicker = false
    @StateObject private var wikipediaService = WikipediaService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with language picker
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(themeColor)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Aprende sobre \(trip.destination)")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if let currentLang = wikipediaPage?.lang {
                        Text("Información en \(languageDisplayName(currentLang))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Language picker button
                Button {
                    showingLanguagePicker = true
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedLanguage.flag)
                            .font(.subheadline)
                        
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
            
            // Content
            if isLoading {
                wikipediaLoadingView
            } else if let page = wikipediaPage {
                WikipediaContentViewV2(
                    page: page,
                    themeColor: themeColor,
                    showingFullArticle: $showingFullArticle
                )
            } else {
                wikipediaErrorView
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(16)
        .sheet(isPresented: $showingLanguagePicker) {
            LanguagePickerSheet(
                selectedLanguage: $selectedLanguage,
                onLanguageChanged: { newLanguage in
                    reloadWikipediaForLanguage(newLanguage)
                }
            )
            .presentationDetents([.medium])
        }
    }
    
    private var wikipediaLoadingView: some View {
        HStack {
            ProgressView()
                .scaleEffect(0.8)
            
            Text("Cargando información...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 20)
    }
    
    private var wikipediaErrorView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.circle")
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text("No se pudo cargar información")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Reintentar") {
                reloadWikipediaForLanguage(selectedLanguage)
            }
            .font(.caption)
            .foregroundColor(themeColor)
        }
        .padding(.vertical, 20)
    }
    
    private func languageDisplayName(_ langCode: String) -> String {
        if let language = SupportedLanguage(rawValue: langCode) {
            return language.displayName
        }
        return langCode.uppercased()
    }
    
    private func reloadWikipediaForLanguage(_ language: SupportedLanguage) {
        selectedLanguage = language
        wikipediaService.selectedLanguage = language
        // Trigger reload in parent component
    }
}

// MARK: - Enhanced Wikipedia Content View
struct WikipediaContentViewV2: View {
    let page: WikipediaPage
    let themeColor: Color
    @Binding var showingFullArticle: Bool
    
    @State private var showingSafariView = false
    
    private var previewText: String {
        guard let extract = page.cleanExtract else { return "No hay información disponible." }
        return extract.count > 300 ? String(extract.prefix(300)) + "..." : extract
    }
    
    private var shouldShowReadMore: Bool {
        guard let extract = page.cleanExtract else { return false }
        return extract.count > 300
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Article title and thumbnail
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    if let title = page.title {
                        Text(title)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(themeColor)
                    }
                    
                    Text(showingFullArticle ? (page.cleanExtract ?? "") : previewText)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .lineLimit(showingFullArticle ? nil : 6)
                }
                
                // Thumbnail if available
                if let thumbnailURL = page.thumbnail?.source,
                   let url = URL(string: thumbnailURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray5))
                            .frame(width: 80, height: 60)
                    }
                    .frame(width: 80, height: 60)
                    .cornerRadius(8)
                }
            }
            
            // Action buttons
            HStack {
                // Read more/less toggle
                if shouldShowReadMore {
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
                
                Spacer()
                
                // Open in browser button
                if let fullURL = page.fullurl,
                   let _ = URL(string: fullURL) {
                    Button {
                        showingSafariView = true
                    } label: {
                        HStack(spacing: 4) {
                            Text("Abrir artículo")
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                }
            }
            
            // Wikipedia credits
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
        .sheet(isPresented: $showingSafariView) {
            if let fullURL = page.fullurl,
               let url = URL(string: fullURL) {
                SafariView(url: url)
            }
        }
    }
}

// MARK: - Language Picker Sheet
struct LanguagePickerSheet: View {
    @Binding var selectedLanguage: SupportedLanguage
    let onLanguageChanged: (SupportedLanguage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(SupportedLanguage.allCases) { language in
                    Button {
                        selectedLanguage = language
                        onLanguageChanged(language)
                        dismiss()
                    } label: {
                        HStack {
                            Text(language.flag)
                                .font(.title3)
                            
                            Text(language.displayName)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if selectedLanguage == language {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                                    .font(.subheadline)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Idioma de Wikipedia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Destination Map Section
struct DestinationMapSection: View {
    let mapInfo: DestinationMapInfo
    let themeColor: Color
    
    @State private var region: MKCoordinateRegion
    @State private var selectedPOI: PointOfInterest?
    @State private var showingPOIDetails = false
    
    init(mapInfo: DestinationMapInfo, themeColor: Color) {
        self.mapInfo = mapInfo
        self.themeColor = themeColor
        self._region = State(initialValue: MKCoordinateRegion(
            center: mapInfo.coordinate.clCoordinate,
            span: mapInfo.defaultSpan.mkSpan
        ))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "map.fill")
                    .foregroundColor(themeColor)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Explora la zona")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("Puntos de interés cercanos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Map view
            Map(coordinateRegion: $region, annotationItems: mapInfo.featuredPOIs) { poi in
                MapAnnotation(coordinate: poi.coordinate.clCoordinate) {
                    Button {
                        selectedPOI = poi
                        showingPOIDetails = true
                    } label: {
                        VStack {
                            Image(systemName: poi.category.icon)
                                .foregroundColor(.white)
                                .font(.caption)
                                .frame(width: 24, height: 24)
                                .background(Color(poi.category.color))
                                .cornerRadius(12)
                            
                            if poi.isRecommended {
                                Circle()
                                    .fill(.orange)
                                    .frame(width: 6, height: 6)
                            }
                        }
                    }
                }
            }
            .frame(height: 200)
            .cornerRadius(12)
            
            // POI Categories Filter (horizontal scroll)
            if !mapInfo.featuredPOIs.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(Set(mapInfo.featuredPOIs.map { $0.category })), id: \.self) { category in
                            POICategoryChip(
                                category: category,
                                isSelected: true, // For now, show all
                                onTap: { }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(16)
        .sheet(isPresented: $showingPOIDetails) {
            if let poi = selectedPOI {
                POIDetailSheet(poi: poi, themeColor: themeColor)
                    .presentationDetents([.medium])
            }
        }
    }
}

// MARK: - POI Category Chip
struct POICategoryChip: View {
    let category: POICategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.caption2)
                
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : Color(category.color))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                isSelected ? Color(category.color) : Color(category.color).opacity(0.15)
            )
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - POI Detail Sheet
struct POIDetailSheet: View {
    let poi: PointOfInterest
    let themeColor: Color
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: poi.category.icon)
                    .foregroundColor(Color(poi.category.color))
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(poi.name)
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Text(poi.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button("Cerrar") {
                    dismiss()
                }
                .font(.subheadline)
                .foregroundColor(themeColor)
            }
            
            // Description
            if let description = poi.description {
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            
            // Rating
            if let rating = poi.rating {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    
                    Text(String(format: "%.1f", rating))
                        .font(.caption)
                        .fontWeight(.medium)
                    
                    Spacer()
                }
            }
            
            // Action buttons
            HStack(spacing: 12) {
                Button("Cómo llegar") {
                    openInMaps()
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(themeColor)
                .cornerRadius(8)
                
                Button("Guardar") {
                    savePOI()
                }
                .font(.subheadline)
                .foregroundColor(themeColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func openInMaps() {
        let mapItem = MKMapItem(placemark: MKPlacemark(
            coordinate: poi.coordinate.clCoordinate
        ))
        mapItem.name = poi.name
        mapItem.openInMaps()
    }
    
    private func savePOI() {
        // Implement save to user's favorites
        print("Saving POI: \(poi.name)")
    }
}

// MARK: - Safari View Wrapper
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
        // No updates needed
    }
}