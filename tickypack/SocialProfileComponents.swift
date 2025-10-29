//
//  SocialProfileComponents.swift
//  tickypack
//
//  Created by LURLAB on 21/10/25.
//

import SwiftUI

// MARK: - Enhanced Profile View (Replacement for current ProfileView)
struct EnhancedSocialProfileView: View {
    @StateObject private var matchingEngine = TravelMatchingEngine.shared
    @State private var selectedSection: SocialSection = .profile
    @State private var showingOnboarding = false
    
    // Sample user profile - in real app this would come from authentication
    @State private var currentUserProfile = UserSocialProfile(
        userId: "current_user",
        displayName: "Alex Viajero",
        bio: "🌍 Explorador apasionado en busca de nuevas aventuras y conexiones auténticas. Me encanta la fotografía de viajes y descubrir culturas locales.",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -28, to: Date()) ?? Date(),
        profileImageURL: nil,
        languages: ["es", "en", "fr"],
        travelStyle: .culturalImmersion,
        travelInterests: [.photography, .food, .art, .museums, .architecture],
        budgetPreference: .midRange,
        groupSizePreference: .smallGroup,
        accommodationPreference: .bnb,
        privacySettings: PrivacySettings(),
        verifications: [.email, .phone, .socialMedia],
        trustScore: 4.3,
        totalReviews: 7,
        averageRating: 4.3,
        connectionsCount: 23,
        tripsCompletedWithBuddies: 4,
        countriesVisited: ["ES", "FR", "IT", "PT", "DE"],
        badges: [.explorer, .connector],
        profileCompletedAt: Date()
    )
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Segmented Control at the top
                socialSectionPicker
                
                // Content based on selected section
                Group {
                    switch selectedSection {
                    case .profile:
                        MyProfileContent(userProfile: $currentUserProfile)
                    case .discovery:
                        DiscoveryFeedContent(userProfile: currentUserProfile)
                    case .connections:
                        ConnectionsContent(userProfile: currentUserProfile)
                    case .messages:
                        MessagesContent(userProfile: currentUserProfile)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Social")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Configuración") {
                            // Settings action
                        }
                        Button("Ayuda") {
                            // Help action
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $showingOnboarding) {
            SocialOnboardingFlow(userProfile: $currentUserProfile)
        }
        .onAppear {
            // Check if user needs social onboarding
            if currentUserProfile.completionPercentage < 60 {
                showingOnboarding = true
            }
        }
    }
    
    private var socialSectionPicker: some View {
        VStack(spacing: 0) {
            Picker("Sección", selection: $selectedSection) {
                ForEach(SocialSection.allCases) { section in
                    Text(section.title).tag(section)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            Divider()
        }
        .background(Color(.systemGray6).opacity(0.3))
    }
}

enum SocialSection: String, CaseIterable, Identifiable {
    case profile = "profile"
    case discovery = "discovery"
    case connections = "connections"
    case messages = "messages"
    
    var id: String { self.rawValue }
    
    var title: String {
        switch self {
        case .profile: return "Mi Perfil"
        case .discovery: return "Descubrir"
        case .connections: return "Conexiones"
        case .messages: return "Mensajes"
        }
    }
    
    var icon: String {
        switch self {
        case .profile: return "person.crop.circle"
        case .discovery: return "magnifyingglass.circle"
        case .connections: return "person.2.circle"
        case .messages: return "message.circle"
        }
    }
}

// MARK: - Content Components
struct MyProfileContent: View {
    @Binding var userProfile: UserSocialProfile
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Profile Header
                ProfileHeaderSection(userProfile: $userProfile)
                
                // Stats Cards
                TravelStatsSection(userProfile: userProfile)
                
                // Badges & Achievements
                if !userProfile.badges.isEmpty {
                    BadgesSection(badges: userProfile.badges)
                }
                
                // Travel History
                TravelHistorySection(userProfile: userProfile)
                
                // Reviews Summary
                if userProfile.totalReviews > 0 {
                    ReviewsSummarySection(userProfile: userProfile)
                }
            }
            .padding(.horizontal)
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileSheet(userProfile: $userProfile)
        }
        .sheet(isPresented: $showingSettings) {
            ProfileSettingsSheet(userProfile: $userProfile)
        }
    }
    
    private func shareProfile() {
        // Implement profile sharing
        print("Sharing profile...")
    }
}

struct DiscoveryFeedContent: View {
    let userProfile: UserSocialProfile
    @StateObject private var matchingEngine = TravelMatchingEngine.shared
    @State private var selectedFilter: DiscoveryFilter = .travelBuddies
    @State private var showingFilters = false
    @State private var discoveredUsers: [UserSocialProfile] = []
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter Selector
            discoveryFilterBar
            
            // Content
            if isLoading {
                ProgressView("Buscando viajeros compatibles...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if discoveredUsers.isEmpty {
                emptyDiscoveryState
            } else {
                discoveryContent
            }
        }
        .sheet(isPresented: $showingFilters) {
            DiscoveryFiltersSheet()
                .presentationDetents([.medium, .large])
        }
        .onAppear {
            loadDiscoveryContent()
        }
    }
    
    private var discoveryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(DiscoveryFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.title,
                        isSelected: selectedFilter == filter,
                        onTap: {
                            selectedFilter = filter
                            loadDiscoveryContent()
                        }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
    }
    
    private var emptyDiscoveryState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.2.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No hay viajeros disponibles")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Intenta ajustar tus filtros o crear un viaje para encontrar compañeros de aventura")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Crear Viaje") {
                // Navigate to trip creation
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.blue)
            .cornerRadius(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var discoveryContent: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(discoveredUsers) { user in
                    TravelerDiscoveryCard(
                        traveler: user,
                        currentUser: userProfile,
                        onConnect: { handleConnectionRequest(to: user) },
                        onSkip: { skipTraveler(user) }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func loadDiscoveryContent() {
        isLoading = true
        
        Task {
            let users = await matchingEngine.getPersonalizedRecommendations(for: userProfile)
            
            await MainActor.run {
                self.discoveredUsers = users
                self.isLoading = false
            }
        }
    }
    
    private func handleConnectionRequest(to user: UserSocialProfile) {
        print("Sending connection request to: \(user.displayName)")
        // Implement connection request logic
    }
    
    private func skipTraveler(_ user: UserSocialProfile) {
        discoveredUsers.removeAll { $0.id == user.id }
    }
}

enum DiscoveryFilter: String, CaseIterable {
    case travelBuddies = "travel_buddies"
    case nearMe = "near_me"
    case upcomingTrips = "upcoming_trips"
    case recommended = "recommended"
    
    var title: String {
        switch self {
        case .travelBuddies: return "Compañeros de Viaje"
        case .nearMe: return "Cerca de Mí"
        case .upcomingTrips: return "Próximos Viajes"
        case .recommended: return "Recomendados"
        }
    }
    
    var icon: String {
        switch self {
        case .travelBuddies: return "figure.2.and.child.holdinghands"
        case .nearMe: return "location.circle"
        case .upcomingTrips: return "calendar.circle"
        case .recommended: return "sparkles"
        }
    }
}

// MARK: - Traveler Discovery Card
struct TravelerDiscoveryCard: View {
    let traveler: UserSocialProfile
    let currentUser: UserSocialProfile
    let onConnect: () -> Void
    let onSkip: () -> Void
    
    @State private var showingFullProfile = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Card Content
            VStack(alignment: .leading, spacing: 16) {
                // Header with photo and basic info
                HStack(spacing: 16) {
                    // Profile image placeholder
                    Circle()
                        .fill(Color(.systemGray5))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(traveler.displayName.prefix(1).uppercased())
                                .font(.title)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(traveler.displayName)
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            if !traveler.verifications.isEmpty {
                                VerificationBadge(verifications: traveler.verifications)
                            }
                        }
                        
                        HStack {
                            Text("\(traveler.age) años")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Circle()
                                .fill(.secondary)
                                .frame(width: 4, height: 4)
                            
                            Text("\(traveler.countriesVisited.count) países")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        // Languages
                        HStack {
                            ForEach(traveler.languages.prefix(3), id: \.self) { langCode in
                                Text(languageFlag(langCode))
                                    .font(.subheadline)
                            }
                        }
                        
                        // Rating if available
                        if traveler.totalReviews > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(.caption)
                                
                                Text(String(format: "%.1f", traveler.averageRating))
                                    .font(.caption)
                                    .fontWeight(.medium)
                                
                                Text("(\(traveler.totalReviews))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Spacer()
                }
                
                // Bio
                Text(traveler.bio)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .lineLimit(3)
                
                // Travel Style & Budget
                HStack {
                    TravelStyleChip(style: traveler.travelStyle)
                    
                    BudgetChip(budget: traveler.budgetPreference)
                    
                    Spacer()
                }
                
                // Common Interests
                let commonInterests = currentUser.travelInterests.intersection(traveler.travelInterests)
                if !commonInterests.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Intereses en común")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        FlowLayout {
                            ForEach(Array(commonInterests.prefix(4)), id: \.self) { interest in
                                InterestTag(interest: interest, isHighlighted: true)
                            }
                        }
                    }
                }
            }
            .padding()
            
            // Action Buttons
            HStack(spacing: 12) {
                Button("Ver Perfil") {
                    showingFullProfile = true
                }
                .font(.subheadline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                Button("Conectar") {
                    onConnect()
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(.blue)
                .cornerRadius(8)
            }
            .padding()
            .background(Color(.systemGray6).opacity(0.5))
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $showingFullProfile) {
            TravelerProfileDetailSheet(traveler: traveler, currentUser: currentUser)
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

// MARK: - Supporting UI Components

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? .blue : Color(.systemGray5))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct VerificationBadge: View {
    let verifications: Set<VerificationType>
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(verifications.prefix(2)), id: \.self) { verification in
                Image(systemName: verification.icon)
                    .font(.caption2)
                    .foregroundColor(Color(verification.color))
            }
            
            if verifications.count > 2 {
                Text("+\(verifications.count - 2)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct TravelStyleChip: View {
    let style: TravelStyle
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: style.icon)
                .font(.caption2)
            Text(style.rawValue)
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundColor(Color(style.color))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(style.color).opacity(0.15))
        .cornerRadius(8)
    }
}

struct BudgetChip: View {
    let budget: SocialBudgetRange
    
    var body: some View {
        Text(budget.dailyRange)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(Color(budget.color))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(budget.color).opacity(0.15))
            .cornerRadius(8)
    }
}

struct InterestTag: View {
    let interest: TravelInterest
    let isHighlighted: Bool
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: interest.icon)
                .font(.caption2)
            Text(interest.rawValue)
                .font(.caption)
        }
        .foregroundColor(isHighlighted ? .blue : .secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isHighlighted ? .blue.opacity(0.15) : Color(.systemGray6))
        )
    }
}

// MARK: - Content Components for other sections
struct ConnectionsContent: View {
    let userProfile: UserSocialProfile
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("Conexiones")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Próximamente: Gestión de conexiones y solicitudes de travel buddies")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Ver Matches Disponibles") {
                // This could switch to discovery tab
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.blue)
            .cornerRadius(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6).opacity(0.1))
    }
}

struct MessagesContent: View {
    let userProfile: UserSocialProfile
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "message.badge")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("Mensajes")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Próximamente: Chat en tiempo real con tus travel buddies y planificación colaborativa")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Conectar con Viajeros") {
                // This could switch to discovery tab
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.green)
            .cornerRadius(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6).opacity(0.1))
    }
}

// MARK: - FlowLayout Helper
struct FlowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews
        )
        return result.bounds
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: CGPoint(
                    x: bounds.minX + result.frames[index].minX,
                    y: bounds.minY + result.frames[index].minY
                ),
                proposal: ProposedViewSize(result.frames[index].size)
            )
        }
    }
}

struct FlowResult {
    var bounds = CGSize.zero
    var frames: [CGRect] = []
    
    init(in maxWidth: CGFloat, subviews: LayoutSubviews) {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if x + size.width > maxWidth {
                x = 0
                y += lineHeight + 8
                lineHeight = 0
            }
            
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            lineHeight = max(lineHeight, size.height)
            x += size.width + 8
            
            bounds.width = max(bounds.width, x - 8)
        }
        
        bounds.height = y + lineHeight
    }
}

#Preview {
    EnhancedSocialProfileView()
}