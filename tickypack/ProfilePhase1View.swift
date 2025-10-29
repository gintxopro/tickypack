//
//  ProfilePhase1View.swift
//  tickypack
//
//  Created by LURLAB on 22/10/25.
//  OnePack Social Phase 1 - Perfil simplificado con networking social
//

import SwiftUI
import Combine

// MARK: - Main Profile View (Phase 1)
struct ProfilePhase1View: View {
    @StateObject private var viewModel = ProfileSocialViewModel()
    @State private var showingEditProfile = false
    @State private var showingAllMatches = false
    @State private var showingDestinationFeed = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // SECCIÓN 1: Identidad del Usuario
                    UserIdentitySection(
                        profile: $viewModel.currentUserProfile,
                        onEditProfile: { showingEditProfile = true }
                    )
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // SECCIÓN 2: Conexión Social (TravelMatch)
                    SocialConnectionSection(
                        viewModel: viewModel,
                        onShowAllMatches: { showingAllMatches = true },
                        onShowCommunity: { showingDestinationFeed = true }
                    )
                }
                .padding(.vertical)
            }
            .background(Color(.systemBackground).ignoresSafeArea())
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileSheet(userProfile: $viewModel.currentUserProfile)
        }
        .sheet(isPresented: $showingAllMatches) {
            TravelMatchScreen(
                viewModel: viewModel,
                currentDestination: viewModel.currentTrip?.destination ?? "Lisboa"
            )
        }
        .sheet(isPresented: $showingDestinationFeed) {
            DestinationFeedScreen(
                currentUser: viewModel.currentUserProfile,
                destination: viewModel.currentTrip?.destination ?? "Lisboa"
            )
        }
    }
}

// MARK: - SECCIÓN 1: Identidad del Usuario
struct UserIdentitySection: View {
    @Binding var profile: UserSocialProfile
    var onEditProfile: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Foto de perfil (más pequeña)
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green, .blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 90, height: 90)
                
                if let imageURL = profile.profileImageURL {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .foregroundColor(.white)
                    }
                    .frame(width: 85, height: 85)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                }
            }
            
            // Nombre y país
            VStack(spacing: 2) {
                Text(profile.displayName)
                    .font(.system(size: 24, weight: .bold, design: .default))
                    .foregroundColor(.primary)
                
                HStack(spacing: 6) {
                    Text(countryFlag(for: profile.languages.first ?? "es"))
                        .font(.title3)
                    Text(countryName(for: profile.languages.first ?? "es"))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            
            // Bio (más compacta)
            if !profile.bio.isEmpty {
                Text(profile.bio)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .lineLimit(2)
            }
            
            // Chips de intereses (máx 4)
            InterestChipsView(interests: Array(profile.travelInterests.prefix(4)))
                .padding(.top, 4)
            
            // Botón editar perfil (más compacto)
            Button(action: onEditProfile) {
                HStack(spacing: 6) {
                    Image(systemName: "pencil")
                        .font(.system(size: 14))
                    Text("Editar perfil")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1.5)
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
    
    private func countryFlag(for languageCode: String) -> String {
        let base: UInt32 = 127397
        var flag = ""
        let code = languageCode.uppercased()
        for scalar in code.unicodeScalars {
            flag.unicodeScalars.append(UnicodeScalar(base + scalar.value)!)
        }
        return flag
    }
    
    private func countryName(for languageCode: String) -> String {
        let locale = Locale(identifier: "es")
        return locale.localizedString(forLanguageCode: languageCode)?.capitalized ?? "España"
    }
}

// MARK: - Interest Chips
struct InterestChipsView: View {
    let interests: [TravelInterest]
    
    var body: some View {
        ProfileFlowLayout(spacing: 8) {
            ForEach(interests, id: \.self) { interest in
                HStack(spacing: 4) {
                    Text(interest.icon)
                        .font(.caption)
                    Text(interest.rawValue)
                        .font(.system(size: 13, weight: .medium))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color(.systemGray5))
                )
                .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 32)
    }
}

// MARK: - FlowLayout Helper
struct ProfileFlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}

// MARK: - SECCIÓN 2: Conexión Social
struct SocialConnectionSection: View {
    @ObservedObject var viewModel: ProfileSocialViewModel
    var onShowAllMatches: () -> Void
    var onShowCommunity: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Título más compacto
            VStack(alignment: .leading, spacing: 4) {
                Text("Conecta con otros viajeros")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("Descubre quién más estará en tu destino.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            // Interruptor Modo Social
            SocialModeToggle(isEnabled: $viewModel.isSocialModeEnabled)
                .padding(.horizontal)
            
            if viewModel.isSocialModeEnabled {
                // Contenido cuando el modo social está activado
                activeSocialContent
            } else {
                // Mensaje para activar el modo social
                inactiveSocialPrompt
            }
        }
        .padding(.vertical)
    }
    
    @ViewBuilder
    private var activeSocialContent: some View {
        VStack(spacing: 16) {
            // Bloque "Mis coincidencias activas"
            if viewModel.activeMatches.isEmpty {
                // Sin coincidencias
                noMatchesView
            } else {
                // Con coincidencias
                activeMatchesView
            }
            
            // Botones de acción
            actionButtons
        }
    }
    
    private var noMatchesView: some View {
        VStack(spacing: 16) {
            Image(systemName: "globe.americas.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue.opacity(0.6))
            
            Text("Aún no hay otros viajeros en tu destino 🌍")
                .font(.headline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            
            Text("Te avisaremos cuando aparezcan.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
        .padding(.horizontal)
    }
    
    private var activeMatchesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mis coincidencias activas")
                .font(.headline)
                .foregroundColor(.primary)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.activeMatches.prefix(5)) { match in
                        TravelMatchCard(
                            match: match,
                            onGreet: { viewModel.greetUser(match) },
                            onFollow: { viewModel.followUser(match) },
                            onChat: { viewModel.openChat(with: match) }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Ver todas las coincidencias
            Button(action: onShowAllMatches) {
                HStack {
                    Image(systemName: "person.2.fill")
                    Text("Ver todas mis coincidencias")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.green, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            // Ver comunidad del destino
            Button(action: onShowCommunity) {
                HStack {
                    Image(systemName: "globe")
                    Text("Ver comunidad del destino")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 2
                        )
                )
                .foregroundColor(.white)
            }
        }
        .padding(.horizontal)
    }
    
    private var inactiveSocialPrompt: some View {
        VStack(spacing: 16) {
            Image(systemName: "airplane.departure")
                .font(.system(size: 50))
                .foregroundColor(.blue.opacity(0.7))
            
            Text("Activa OnePack Social ✈️")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("Podrás ver quién viaja al mismo lugar y conectar con ellos.")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
        .padding(.horizontal)
    }
}

// MARK: - Social Mode Toggle
struct SocialModeToggle: View {
    @Binding var isEnabled: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Modo Social")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(isEnabled ? "Estás visible para otros viajeros" : "Actívalo para ser visible")
                        .font(.caption)
                        .foregroundColor(isEnabled ? .green : .gray)
                        .fontWeight(isEnabled ? .medium : .regular)
                }
                
                Spacer()
                
                Toggle("", isOn: $isEnabled)
                    .labelsHidden()
                    .toggleStyle(SwitchToggleStyle(tint: .green))
            }
            
            // Descripción explicativa
            VStack(alignment: .leading, spacing: 6) {
                if isEnabled {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                        Text("Entras en la red social de OnePack y puedes contactar con otros viajeros que vayan a tu mismo destino.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lock.circle.fill")
                            .foregroundColor(.gray)
                            .font(.caption)
                        Text("Nadie sabrá dónde estás ni qué viajes tienes planeados. Tu privacidad está protegida.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

// MARK: - Travel Match Card
struct TravelMatchCard: View {
    let match: UserSocialProfile
    var onGreet: () -> Void
    var onFollow: () -> Void
    var onChat: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Foto y nombre
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(match.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.caption)
                        Text("Lisboa") // Destino compartido
                            .font(.caption)
                    }
                    .foregroundColor(.gray)
                }
            }
            
            // Intereses compartidos
            HStack(spacing: 4) {
                ForEach(Array(match.travelInterests.prefix(3)), id: \.self) { interest in
                    Text(interest.icon)
                        .font(.caption2)
                        .padding(4)
                        .background(Circle().fill(Color.white.opacity(0.1)))
                }
            }
            
            Divider()
            
            // Botones de acción
            HStack(spacing: 8) {
                ActionButton(icon: "hand.wave.fill", action: onGreet)
                ActionButton(icon: "heart.fill", action: onFollow)
                ActionButton(icon: "message.fill", action: onChat)
            }
        }
        .padding()
        .frame(width: 220)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
                .shadow(color: Color.primary.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Action Button
struct ActionButton: View {
    let icon: String
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemBlue).opacity(0.15))
                )
        }
    }
}

// MARK: - ViewModel
class ProfileSocialViewModel: ObservableObject {
    @Published var currentUserProfile: UserSocialProfile
    @Published var isSocialModeEnabled: Bool = true
    @Published var activeMatches: [UserSocialProfile] = []
    @Published var currentTrip: VisibleTrip?
    
    init() {
        // Usuario de ejemplo
        self.currentUserProfile = UserSocialProfile(
            userId: "current_user",
            displayName: "María López",
            bio: "Apasionada de los viajes y los atardeceres 🌅",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -28, to: Date()) ?? Date(),
            profileImageURL: nil,
            languages: ["es", "en"],
            travelStyle: .culturalImmersion,
            travelInterests: [.food, .photography, .art, .museums, .architecture],
            budgetPreference: .midRange,
            groupSizePreference: .smallGroup,
            accommodationPreference: .bnb,
            privacySettings: PrivacySettings(),
            verifications: [.email, .phone],
            trustScore: 4.5,
            totalReviews: 12,
            averageRating: 4.5,
            connectionsCount: 15,
            tripsCompletedWithBuddies: 3,
            countriesVisited: ["ES", "PT", "FR", "IT"],
            badges: [.explorer, .connector]
        )
        
        // Viaje actual
        self.currentTrip = VisibleTrip(
            userId: "current_user",
            destination: "Lisboa",
            destinationCountry: "Portugal",
            startDate: Date(),
            endDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        )
        
        // Cargar matches de ejemplo
        loadSampleMatches()
    }
    
    private func loadSampleMatches() {
        activeMatches = [
            UserSocialProfile(
                userId: "user_1",
                displayName: "Carlos Ruiz",
                bio: "Amante de la fotografía",
                dateOfBirth: Calendar.current.date(byAdding: .year, value: -30, to: Date()) ?? Date(),
                languages: ["es"],
                travelStyle: .soloExplorer,
                travelInterests: [.photography, .food, .nature],
                budgetPreference: .budget,
                groupSizePreference: .flexible,
                accommodationPreference: .hostel,
                privacySettings: PrivacySettings()
            ),
            UserSocialProfile(
                userId: "user_2",
                displayName: "Ana Torres",
                bio: "Explorando Europa 🇪🇺",
                dateOfBirth: Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date(),
                languages: ["es", "en"],
                travelStyle: .culturalImmersion,
                travelInterests: [.museums, .art, .history],
                budgetPreference: .midRange,
                groupSizePreference: .couple,
                accommodationPreference: .bnb,
                privacySettings: PrivacySettings()
            )
        ]
    }
    
    func greetUser(_ user: UserSocialProfile) {
        print("👋 Saludando a \(user.displayName)")
        HapticManager.shared.greetFeedback()
        // Implementar lógica de saludo
    }
    
    func followUser(_ user: UserSocialProfile) {
        print("❤️ Siguiendo a \(user.displayName)")
        HapticManager.shared.followFeedback()
        // Implementar lógica de seguimiento
    }
    
    func openChat(with user: UserSocialProfile) {
        print("💬 Abriendo chat con \(user.displayName)")
        HapticManager.shared.selection()
        // Implementar navegación a chat
    }
}

#Preview {
    ProfilePhase1View()
}
