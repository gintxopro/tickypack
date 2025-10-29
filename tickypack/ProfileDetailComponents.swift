//
//  ProfileDetailComponents.swift
//  tickypack
//
//  Created by LURLAB on 21/10/25.
//

import SwiftUI

// MARK: - Profile Header Section
struct ProfileHeaderSection: View {
    @Binding var userProfile: UserSocialProfile
    @State private var showingImagePicker = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Profile Image and Basic Info
            VStack(spacing: 12) {
                // Profile Image
                Button {
                    showingImagePicker = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 120, height: 120)
                        
                        if let imageURL = userProfile.profileImageURL {
                            // AsyncImage would be used here for real image URLs
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Text("📸")
                                        .font(.title)
                                )
                        } else {
                            Text(userProfile.displayName.prefix(2).uppercased())
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        
                        // Edit indicator
                        Circle()
                            .fill(.white)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 16))
                            )
                            .offset(x: 40, y: 40)
                            .shadow(radius: 4)
                    }
                }
                
                // Name and Verification
                VStack(spacing: 4) {
                    Text(userProfile.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack {
                        Text("\(userProfile.age) años")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        if !userProfile.verifications.isEmpty {
                            Circle()
                                .fill(.secondary)
                                .frame(width: 4, height: 4)
                            
                            VerificationBadge(verifications: userProfile.verifications)
                        }
                    }
                }
            }
            
            // Bio Section
            VStack(alignment: .leading, spacing: 8) {
                if !userProfile.bio.isEmpty {
                    Text(userProfile.bio)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Languages and Travel Style
                HStack(spacing: 16) {
                    // Languages
                    if !userProfile.languages.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "globe")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            ForEach(userProfile.languages.prefix(3), id: \.self) { langCode in
                                Text(languageFlag(langCode))
                                    .font(.subheadline)
                            }
                        }
                    }
                    
                    // Travel Style
                    TravelStyleChip(style: userProfile.travelStyle)
                    
                    Spacer()
                }
                .padding(.horizontal)
            }
            
            // Completion Progress
            if userProfile.completionPercentage < 100 {
                ProfileCompletionCard(userProfile: userProfile)
            }
        }
        .padding(.vertical)
        .background(Color(.systemGray6).opacity(0.3))
        .cornerRadius(16)
        .sheet(isPresented: $showingImagePicker) {
            ImagePickerSheet(userProfile: $userProfile)
        }
    }
    
    private func languageFlag(_ langCode: String) -> String {
        switch langCode {
        case "es": return "🇪🇸"
        case "en": return "🇺🇸"
        case "fr": return "🇫🇷"
        case "de": return "🇩🇪"
        case "it": return "🇮🇹"
        case "pt": return "🇵🇹"
        default: return "🌍"
        }
    }
}

// MARK: - Travel Stats Section
struct TravelStatsSection: View {
    let userProfile: UserSocialProfile
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Estadísticas de Viaje")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Países Visitados",
                    value: "\(userProfile.countriesVisited.count)",
                    icon: "globe.americas.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Conexiones",
                    value: "\(userProfile.connectionsCount)",
                    icon: "person.2.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Viajes con Buddies",
                    value: "\(userProfile.tripsCompletedWithBuddies)",
                    icon: "figure.2.and.child.holdinghands",
                    color: .orange
                )
                
                StatCard(
                    title: "Rating Promedio",
                    value: userProfile.averageRating > 0 ? String(format: "%.1f", userProfile.averageRating) : "N/A",
                    icon: "star.fill",
                    color: .yellow
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Badges Section
struct BadgesSection: View {
    let badges: Set<TravelBadge>
    @State private var showingAllBadges = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Logros y Badges")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if badges.count > 4 {
                    Button("Ver todos") {
                        showingAllBadges = true
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(Array(badges.prefix(showingAllBadges ? badges.count : 4)), id: \.self) { badge in
                    BadgeCard(badge: badge)
                }
            }
        }
        .sheet(isPresented: $showingAllBadges) {
            AllBadgesSheet(userBadges: badges)
        }
    }
}

struct BadgeCard: View {
    let badge: TravelBadge
    @State private var showingDetail = false
    
    var body: some View {
        Button {
            showingDetail = true
        } label: {
            VStack(spacing: 6) {
                Image(systemName: badge.icon)
                    .font(.title3)
                    .foregroundColor(Color(badge.color))
                
                Text(badge.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(badge.color).opacity(0.1))
            .cornerRadius(10)
        }
        .buttonStyle(PlainButtonStyle())
        .popover(isPresented: $showingDetail) {
            BadgeDetailPopover(badge: badge)
        }
    }
}

struct BadgeDetailPopover: View {
    let badge: TravelBadge
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: badge.icon)
                .font(.title)
                .foregroundColor(Color(badge.color))
            
            Text(badge.rawValue)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(badge.requirements)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(width: 200)
    }
}

// MARK: - Travel History Section
struct TravelHistorySection: View {
    let userProfile: UserSocialProfile
    @State private var showingFullHistory = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Historial de Viajes")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Ver todo") {
                    showingFullHistory = true
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            if userProfile.countriesVisited.isEmpty {
                EmptyTravelHistoryView()
            } else {
                RecentTripsPreview(countries: userProfile.countriesVisited)
            }
        }
        .sheet(isPresented: $showingFullHistory) {
            TravelHistorySheet(userProfile: userProfile)
        }
    }
}

struct EmptyTravelHistoryView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "airplane.departure")
                .font(.title)
                .foregroundColor(.secondary)
            
            Text("¡Tu primera aventura te espera!")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button("Crear Viaje") {
                // Navigate to trip creation
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.blue)
            .cornerRadius(16)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.systemGray6).opacity(0.3))
        .cornerRadius(12)
    }
}

struct RecentTripsPreview: View {
    let countries: Set<String>
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(countries.prefix(6)), id: \.self) { countryCode in
                    CountryCard(countryCode: countryCode)
                }
                
                if countries.count > 6 {
                    MoreCountriesCard(additionalCount: countries.count - 6)
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

struct CountryCard: View {
    let countryCode: String
    
    var body: some View {
        VStack(spacing: 6) {
            Text(countryFlag(countryCode))
                .font(.title)
            
            Text(countryName(countryCode))
                .font(.caption2)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 70, height: 70)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func countryFlag(_ countryCode: String) -> String {
        switch countryCode {
        case "ES": return "🇪🇸"
        case "FR": return "🇫🇷"
        case "IT": return "🇮🇹"
        case "PT": return "🇵🇹"
        case "DE": return "🇩🇪"
        case "US": return "🇺🇸"
        case "JP": return "🇯🇵"
        case "AU": return "🇦🇺"
        case "MA": return "🇲🇦"
        case "CH": return "🇨🇭"
        case "AT": return "🇦🇹"
        case "NO": return "🇳🇴"
        case "IS": return "🇮🇸"
        default: return "🌍"
        }
    }
    
    private func countryName(_ countryCode: String) -> String {
        switch countryCode {
        case "ES": return "España"
        case "FR": return "Francia"
        case "IT": return "Italia"
        case "PT": return "Portugal"
        case "DE": return "Alemania"
        case "US": return "Estados Unidos"
        case "JP": return "Japón"
        case "AU": return "Australia"
        case "MA": return "Marruecos"
        case "CH": return "Suiza"
        case "AT": return "Austria"
        case "NO": return "Noruega"
        case "IS": return "Islandia"
        default: return countryCode
        }
    }
}

struct MoreCountriesCard: View {
    let additionalCount: Int
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "plus.circle.fill")
                .font(.title)
                .foregroundColor(.blue)
            
            Text("+\(additionalCount)")
                .font(.caption)
                .fontWeight(.semibold)
        }
        .frame(width: 70, height: 70)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Reviews Summary Section
struct ReviewsSummarySection: View {
    let userProfile: UserSocialProfile
    @State private var showingAllReviews = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Reseñas de Viajeros")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Ver todas") {
                    showingAllReviews = true
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            // Rating Summary
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(String(format: "%.1f", userProfile.averageRating))
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack(spacing: 2) {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= Int(userProfile.averageRating.rounded()) ? "star.fill" : "star")
                                    .font(.subheadline)
                                    .foregroundColor(.yellow)
                            }
                        }
                    }
                    
                    Text("Basado en \(userProfile.totalReviews) reseñas")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Quick stats
                VStack(alignment: .trailing, spacing: 2) {
                    StatRow(label: "Comunicación", value: "4.8")
                    StatRow(label: "Confiabilidad", value: "4.7")
                    StatRow(label: "Amabilidad", value: "4.9")
                }
            }
            .padding()
            .background(Color(.systemGray6).opacity(0.3))
            .cornerRadius(12)
        }
        .sheet(isPresented: $showingAllReviews) {
            ReviewsSheet(userProfile: userProfile)
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
        }
    }
}

// MARK: - Profile Completion Card
struct ProfileCompletionCard: View {
    let userProfile: UserSocialProfile
    @State private var showingCompletionTips = false
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Completa tu perfil")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Text("\(Int(userProfile.completionPercentage))% completado")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button("Completar") {
                    showingCompletionTips = true
                }
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 6)
                    
                    Rectangle()
                        .fill(.blue)
                        .frame(width: geometry.size.width * (userProfile.completionPercentage / 100), height: 6)
                }
            }
            .frame(height: 6)
            .cornerRadius(3)
        }
        .padding()
        .background(Color.blue.opacity(0.05))
        .cornerRadius(12)
        .sheet(isPresented: $showingCompletionTips) {
            ProfileCompletionSheet(userProfile: userProfile)
        }
    }
}

// MARK: - Placeholder Sheets (to be implemented)
struct ImagePickerSheet: View {
    @Binding var userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Selector de Imagen")
                    .font(.title2)
                Text("Próximamente: Integración con cámara y galería")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Foto de Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct EditProfileSheet: View {
    @Binding var userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Editor de Perfil")
                    .font(.title2)
                Text("Próximamente: Formulario completo de edición")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") { dismiss() }
                }
            }
        }
    }
}

struct ProfileSettingsSheet: View {
    @Binding var userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Configuración")
                    .font(.title2)
                Text("Próximamente: Configuración de privacidad y preferencias")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct AllBadgesSheet: View {
    let userBadges: Set<TravelBadge>
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(Array(userBadges), id: \.self) { badge in
                        BadgeCard(badge: badge)
                    }
                }
                .padding()
            }
            .navigationTitle("Todos los Logros")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct TravelHistorySheet: View {
    let userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Historial Completo")
                    .font(.title2)
                Text("Próximamente: Timeline detallado de viajes")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Historial de Viajes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct ReviewsSheet: View {
    let userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Todas las Reseñas")
                    .font(.title2)
                Text("Próximamente: Lista completa de reseñas y comentarios")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Reseñas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct ProfileCompletionSheet: View {
    let userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Completar Perfil")
                    .font(.title2)
                Text("Próximamente: Guía paso a paso para completar el perfil")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Completar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct DiscoveryFiltersSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Filtros de Búsqueda")
                    .font(.title2)
                Text("Próximamente: Filtros avanzados de matching")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Filtros")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct TravelerProfileDetailSheet: View {
    let traveler: UserSocialProfile
    let currentUser: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Perfil de \(traveler.displayName)")
                    .font(.title2)
                Text("Próximamente: Vista detallada del perfil de otros usuarios")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct SocialOnboardingFlow: View {
    @Binding var userProfile: UserSocialProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Bienvenido a TickyPack Social")
                    .font(.title2)
                Text("Próximamente: Flujo de onboarding social paso a paso")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Configuración Social")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Omitir") { dismiss() }
                }
            }
        }
    }
}