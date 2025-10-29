//
//  ExploreView.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import SwiftUI

struct ExploreView: View {
    @StateObject private var dataStore = DataStore.shared
    @State private var recommendations: [TravelRecommendation] = []
    @State private var selectedCategories: Set<RecommendationCategory> = Set(RecommendationCategory.allCases)
    @State private var showingFilters = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // Header
                    headerSection
                    
                    // Category filters
                    categoryFiltersSection
                    
                    // Recommendations feed
                    if recommendations.isEmpty {
                        emptyStateView
                    } else {
                        recommendationsFeed
                    }
                }
                .padding()
            }
            .navigationTitle("Explorar")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadRecommendations()
            }
            .refreshable {
                loadRecommendations()
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.accentColor)
                    .font(.title2)
                
                Text("Inspiración para tus viajes")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            
            if !userDestinations.isEmpty {
                Text("Descubre lugares increíbles en: \(userDestinations.joined(separator: ", "))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                Text("Planifica un viaje para ver recomendaciones personalizadas")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var categoryFiltersSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(RecommendationCategory.allCases) { category in
                    categoryFilterButton(category)
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func categoryFilterButton(_ category: RecommendationCategory) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                if selectedCategories.contains(category) {
                    selectedCategories.remove(category)
                } else {
                    selectedCategories.insert(category)
                }
                filterRecommendations()
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.caption)
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selectedCategories.contains(category) ? Color.accentColor : Color(.systemGray6))
            .foregroundColor(selectedCategories.contains(category) ? .white : .primary)
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var recommendationsFeed: some View {
        LazyVStack(spacing: 16) {
            ForEach(filteredRecommendations) { recommendation in
                RecommendationCard(recommendation: recommendation)
            }
        }
    }
    
    private var filteredRecommendations: [TravelRecommendation] {
        if selectedCategories.isEmpty {
            return recommendations
        }
        return recommendations.filter { selectedCategories.contains($0.category) }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "map")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("¡Planifica tu primer viaje!")
                    .font(.headline)
                
                Text("Añade destinos a tus viajes para recibir recomendaciones personalizadas")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
    }
    
    private var userDestinations: [String] {
        Array(Set(dataStore.trips.map { $0.destination }))
    }
    
    private func loadRecommendations() {
        let destinations = userDestinations
        recommendations = RecommendationEngine.shared.getRecommendationsFor(destinations: destinations)
    }
    
    private func filterRecommendations() {
        // Las recomendaciones ya están filtradas por la computed property filteredRecommendations
    }
}

#Preview {
    ExploreView()
}