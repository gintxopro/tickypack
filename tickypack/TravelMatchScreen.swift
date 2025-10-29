//
//  TravelMatchScreen.swift
//  tickypack
//
//  Created by LURLAB on 22/10/25.
//  Phase 1 - Pantalla de coincidencias de viaje
//

import SwiftUI

struct TravelMatchScreen: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ProfileSocialViewModel
    let currentDestination: String
    
    @State private var selectedInterestFilter: TravelInterest? = nil
    @State private var showingFilters = false
    
    var filteredMatches: [UserSocialProfile] {
        guard let filter = selectedInterestFilter else {
            return viewModel.activeMatches
        }
        return viewModel.activeMatches.filter { $0.travelInterests.contains(filter) }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header con destino
                destinationHeader
                
                // Filter bar
                filterBar
                
                // Lista de coincidencias
                if filteredMatches.isEmpty {
                    emptyStateView
                } else {
                    matchesList
                }
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Coincidencias")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingFilters = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .sheet(isPresented: $showingFilters) {
            InterestFilterSheet(selectedInterest: $selectedInterestFilter)
        }
    }
    
    private var destinationHeader: some View {
        HStack {
            Image(systemName: "mappin.circle.fill")
                .foregroundColor(.blue)
            
            Text("Viajeros en \(currentDestination)")
                .font(.headline)
                .foregroundColor(.white)
            
            Spacer()
            
            Text("\(filteredMatches.count)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
        .padding()
        .background(Color.white.opacity(0.05))
    }
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // Botón "Todos"
                MatchFilterChip(
                    title: "Todos",
                    icon: "person.2",
                    isSelected: selectedInterestFilter == nil,
                    action: { selectedInterestFilter = nil }
                )
                
                // Chips de intereses
                ForEach(TravelInterest.allCases.prefix(8), id: \.self) { interest in
                    MatchFilterChip(
                        title: interest.rawValue,
                        icon: interest.icon,
                        isSelected: selectedInterestFilter == interest,
                        action: { selectedInterestFilter = interest }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.03))
    }
    
    private var matchesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredMatches) { match in
                    ExpandedMatchCard(
                        match: match,
                        compatibilityScore: 85, // Calcular desde TravelMatchingEngine
                        onGreet: { viewModel.greetUser(match) },
                        onFollow: { viewModel.followUser(match) },
                        onChat: { viewModel.openChat(with: match) }
                    )
                }
            }
            .padding()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No hay coincidencias")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Intenta cambiar los filtros")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Filter Chip
struct MatchFilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? Color.blue : Color.white.opacity(0.1))
            )
            .foregroundColor(isSelected ? .white : .gray)
        }
    }
}

// MARK: - Expanded Match Card
struct ExpandedMatchCard: View {
    let match: UserSocialProfile
    let compatibilityScore: Int
    var onGreet: () -> Void
    var onFollow: () -> Void
    var onChat: () -> Void
    
    @State private var showingAnimation = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header: foto, nombre, país
            HStack(spacing: 12) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(match.displayName)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "flag.fill")
                            .font(.caption)
                        Text(match.languages.first?.uppercased() ?? "ES")
                            .font(.caption)
                    }
                    .foregroundColor(.gray)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", match.averageRating))
                            .fontWeight(.semibold)
                        Text("(\(match.totalReviews))")
                            .foregroundColor(.gray)
                    }
                    .font(.caption)
                    .foregroundColor(.white)
                }
                
                Spacer()
                
                // Compatibility score
                VStack(spacing: 2) {
                    Text("\(compatibilityScore)%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("Compatible")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            
            // Bio
            if !match.bio.isEmpty {
                Text(match.bio)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
            }
            
            // Travel interests
            VStack(alignment: .leading, spacing: 8) {
                Text("Intereses")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                ProfileFlowLayout(spacing: 6) {
                    ForEach(Array(match.travelInterests.prefix(6)), id: \.self) { interest in
                        HStack(spacing: 4) {
                            Text(interest.icon)
                                .font(.caption2)
                            Text(interest.rawValue)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.blue.opacity(0.2))
                        )
                        .foregroundColor(.white)
                    }
                }
            }
            
            Divider()
                .background(Color.white.opacity(0.2))
            
            // Action buttons
            HStack(spacing: 12) {
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        showingAnimation = true
                    }
                    onGreet()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showingAnimation = false
                    }
                }) {
                    HStack {
                        Image(systemName: "hand.wave.fill")
                        Text("Saludar")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.orange, .yellow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .scaleEffect(showingAnimation ? 1.1 : 1.0)
                
                Button(action: onFollow) {
                    HStack {
                        Image(systemName: "heart.fill")
                        Text("Seguir")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.red.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                Button(action: onChat) {
                    Image(systemName: "message.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 50)
                        .padding(.vertical, 12)
                        .background(Color.blue.opacity(0.8))
                        .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
        )
    }
}

// MARK: - Interest Filter Sheet
struct InterestFilterSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedInterest: TravelInterest?
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Button(action: {
                        selectedInterest = nil
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "person.2")
                            Text("Mostrar todos")
                            Spacer()
                            if selectedInterest == nil {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
                
                Section("Filtrar por interés") {
                    ForEach(TravelInterest.allCases, id: \.self) { interest in
                        Button(action: {
                            selectedInterest = interest
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: interest.icon)
                                Text(interest.rawValue)
                                Spacer()
                                if selectedInterest == interest {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Filtros")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TravelMatchScreen(
        viewModel: ProfileSocialViewModel(),
        currentDestination: "Lisboa"
    )
}
