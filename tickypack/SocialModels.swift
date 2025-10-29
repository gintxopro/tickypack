//
//  SocialModels.swift
//  tickypack
//
//  Created by LURLAB on 21/10/25.
//

import Foundation
import SwiftUI

// MARK: - User Social Profile

struct UserSocialProfile: Identifiable, Codable {
    var id: UUID = UUID()
    let userId: String // Links to main user account
    
    // Basic Profile Info
    var displayName: String
    var bio: String
    var dateOfBirth: Date
    var profileImageURL: String?
    var languages: [String] // ISO language codes
    
    // Travel Preferences
    var travelStyle: TravelStyle
    var travelInterests: Set<TravelInterest>
    var budgetPreference: SocialBudgetRange
    var groupSizePreference: GroupSizePreference
    var accommodationPreference: SocialAccommodationType
    
    // Social Settings
    var privacySettings: PrivacySettings
    var isProfilePublic: Bool = true
    var allowsLocationSharing: Bool = false
    var acceptsDirectMessages: Bool = true
    
    // Verification & Trust
    var verifications: Set<VerificationType> = []
    var trustScore: Double = 0.0 // 0.0 - 5.0
    var totalReviews: Int = 0
    var averageRating: Double = 0.0
    
    // Social Stats
    var connectionsCount: Int = 0
    var tripsCompletedWithBuddies: Int = 0
    var countriesVisited: Set<String> = [] // ISO country codes
    var badges: Set<TravelBadge> = []
    
    // Timestamps
    var createdAt: Date = Date()
    var lastActiveAt: Date = Date()
    var profileCompletedAt: Date?
    
    var age: Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 0
    }
    
    var completionPercentage: Double {
        let totalFields: Double = 10
        var completedFields: Double = 0
        
        if !displayName.isEmpty { completedFields += 1 }
        if !bio.isEmpty { completedFields += 1 }
        if profileImageURL != nil { completedFields += 1 }
        if !languages.isEmpty { completedFields += 1 }
        if !travelInterests.isEmpty { completedFields += 1 }
        if !verifications.isEmpty { completedFields += 1 }
        if connectionsCount > 0 { completedFields += 1 }
        if !countriesVisited.isEmpty { completedFields += 1 }
        if averageRating > 0 { completedFields += 1 }
        if profileCompletedAt != nil { completedFields += 1 }
        
        return (completedFields / totalFields) * 100
    }
}

// MARK: - Travel Preferences Enums

enum TravelStyle: String, CaseIterable, Codable {
    case soloExplorer = "Solo Explorer"
    case groupAdventurer = "Group Adventurer" 
    case budgetBackpacker = "Budget Backpacker"
    case luxurySeeker = "Luxury Seeker"
    case culturalImmersion = "Cultural Immersion"
    case adventureSports = "Adventure Sports"
    case relaxationFocused = "Relaxation Focused"
    case businessTraveler = "Business Traveler"
    case familyTravel = "Family Travel"
    case romanticGetaway = "Romantic Getaway"
    
    var icon: String {
        switch self {
        case .soloExplorer: return "figure.walk"
        case .groupAdventurer: return "person.3.fill"
        case .budgetBackpacker: return "backpack.fill"
        case .luxurySeeker: return "crown.fill"
        case .culturalImmersion: return "building.columns.fill"
        case .adventureSports: return "mountain.2.fill"
        case .relaxationFocused: return "sun.max.fill"
        case .businessTraveler: return "briefcase.fill"
        case .familyTravel: return "house.fill"
        case .romanticGetaway: return "heart.fill"
        }
    }
    
    var color: String {
        switch self {
        case .soloExplorer: return "blue"
        case .groupAdventurer: return "green" 
        case .budgetBackpacker: return "orange"
        case .luxurySeeker: return "purple"
        case .culturalImmersion: return "brown"
        case .adventureSports: return "red"
        case .relaxationFocused: return "yellow"
        case .businessTraveler: return "gray"
        case .familyTravel: return "pink"
        case .romanticGetaway: return "red"
        }
    }
}

enum TravelInterest: String, CaseIterable, Codable, Hashable {
    case museums = "Museos"
    case nightlife = "Vida Nocturna"
    case hiking = "Senderismo"
    case beaches = "Playas"
    case food = "Gastronomía"
    case photography = "Fotografía"
    case shopping = "Compras"
    case architecture = "Arquitectura"
    case nature = "Naturaleza"
    case sports = "Deportes"
    case music = "Música"
    case history = "Historia"
    case art = "Arte"
    case festivals = "Festivales"
    case wellness = "Bienestar"
    
    var icon: String {
        switch self {
        case .museums: return "building.2.crop.circle"
        case .nightlife: return "music.note.house"
        case .hiking: return "figure.hiking"
        case .beaches: return "sun.and.horizon"
        case .food: return "fork.knife.circle"
        case .photography: return "camera.fill"
        case .shopping: return "bag.fill"
        case .architecture: return "building.columns"
        case .nature: return "leaf.fill"
        case .sports: return "figure.run"
        case .music: return "music.note"
        case .history: return "book.closed"
        case .art: return "paintbrush.fill"
        case .festivals: return "party.popper"
        case .wellness: return "heart.circle"
        }
    }
}

enum SocialBudgetRange: String, CaseIterable, Codable {
    case ultraBudget = "Ultra Económico" // <30€/day
    case budget = "Económico" // 30-60€/day  
    case midRange = "Medio" // 60-120€/day
    case upscale = "Alto" // 120-250€/day
    case luxury = "Lujo" // >250€/day
    
    var dailyRange: String {
        switch self {
        case .ultraBudget: return "< 30€/día"
        case .budget: return "30-60€/día"
        case .midRange: return "60-120€/día"
        case .upscale: return "120-250€/día"
        case .luxury: return "> 250€/día"
        }
    }
    
    var color: String {
        switch self {
        case .ultraBudget: return "green"
        case .budget: return "blue"
        case .midRange: return "orange"
        case .upscale: return "purple"
        case .luxury: return "gold"
        }
    }
}

enum GroupSizePreference: String, CaseIterable, Codable {
    case solo = "Solo"
    case couple = "Pareja"
    case smallGroup = "Grupo Pequeño (3-5)"
    case mediumGroup = "Grupo Medio (6-10)"
    case largeGroup = "Grupo Grande (10+)"
    case flexible = "Flexible"
    
    var maxSize: Int {
        switch self {
        case .solo: return 1
        case .couple: return 2
        case .smallGroup: return 5
        case .mediumGroup: return 10
        case .largeGroup: return 20
        case .flexible: return 100
        }
    }
}

enum SocialAccommodationType: String, CaseIterable, Codable {
    case hostel = "Hostales"
    case hotel = "Hoteles"
    case bnb = "Airbnb/B&B"
    case camping = "Camping"
    case luxury = "Hoteles de Lujo"
    case unique = "Alojamientos Únicos"
    case flexible = "Flexible"
    
    var icon: String {
        switch self {
        case .hostel: return "bed.double"
        case .hotel: return "building.fill"
        case .bnb: return "house.fill"
        case .camping: return "tent.fill"
        case .luxury: return "crown.fill"
        case .unique: return "star.fill"
        case .flexible: return "questionmark.circle"
        }
    }
}

// MARK: - Verification System

enum VerificationType: String, CaseIterable, Codable {
    case email = "Email"
    case phone = "Teléfono"
    case governmentId = "Documento de Identidad"
    case socialMedia = "Redes Sociales"
    case videoCall = "Video Llamada"
    case references = "Referencias"
    
    var icon: String {
        switch self {
        case .email: return "envelope.fill"
        case .phone: return "phone.fill"
        case .governmentId: return "person.text.rectangle.fill"
        case .socialMedia: return "person.2.fill"
        case .videoCall: return "video.fill"
        case .references: return "person.3.fill"
        }
    }
    
    var trustPoints: Int {
        switch self {
        case .email: return 10
        case .phone: return 20
        case .socialMedia: return 15
        case .governmentId: return 50
        case .videoCall: return 30
        case .references: return 25
        }
    }
    
    var color: String {
        switch self {
        case .email: return "blue"
        case .phone: return "green"
        case .governmentId: return "purple"
        case .socialMedia: return "orange"
        case .videoCall: return "red"
        case .references: return "cyan"
        }
    }
}

// MARK: - Privacy Settings

struct PrivacySettings: Codable {
    var profileVisibility: ProfileVisibility = .public
    var ageVisibility: AgeVisibility = .ageRange
    var locationPrecision: LocationPrecision = .city
    var allowMessagesFrom: MessagePermission = .verified
    var showOnlineStatus: Bool = true
    var showTravelHistory: Bool = true
    var allowPhotoDownload: Bool = false
    
    enum ProfileVisibility: String, CaseIterable, Codable {
        case `public` = "Público"
        case friendsOnly = "Solo Conexiones" 
        case `private` = "Privado"
    }
    
    enum AgeVisibility: String, CaseIterable, Codable {
        case exact = "Edad Exacta"
        case ageRange = "Rango de Edad"
        case hidden = "Oculto"
    }
    
    enum LocationPrecision: String, CaseIterable, Codable {
        case exact = "Ubicación Exacta"
        case city = "Ciudad"
        case country = "País"
        case hidden = "Oculto"
    }
    
    enum MessagePermission: String, CaseIterable, Codable {
        case everyone = "Cualquiera"
        case verified = "Solo Verificados"
        case mutual = "Solo Conexiones Mutuas"
        case none = "Nadie"
    }
}

// MARK: - Travel Badges & Achievements

enum TravelBadge: String, CaseIterable, Codable {
    // Travel Volume
    case explorer = "Explorador" // 10+ países
    case globetrotter = "Trotamundos" // 25+ países
    case worldTraveler = "Viajero Mundial" // 50+ países
    
    // Social
    case connector = "Conector" // 25+ conexiones
    case ambassador = "Embajador" // 100+ conexiones
    case communityLeader = "Líder Comunitario" // 500+ conexiones
    
    // Quality
    case fiveStars = "5 Estrellas" // 4.8+ rating
    case trusted = "Confiable" // 50+ reviews
    case expert = "Experto" // 100+ reviews
    
    // Special
    case earlyAdopter = "Pionero" // First 1000 users
    case verified = "Verificado Premium" // All verifications
    case helper = "Ayudante" // Helped 50+ travelers
    
    var icon: String {
        switch self {
        case .explorer: return "globe.americas"
        case .globetrotter: return "globe.central.south.asia"
        case .worldTraveler: return "globe"
        case .connector: return "person.2"
        case .ambassador: return "person.3"
        case .communityLeader: return "crown"
        case .fiveStars: return "star.fill"
        case .trusted: return "shield.checkered"
        case .expert: return "graduationcap"
        case .earlyAdopter: return "sparkles"
        case .verified: return "checkmark.seal"
        case .helper: return "heart.fill"
        }
    }
    
    var color: String {
        switch self {
        case .explorer: return "green"
        case .globetrotter: return "blue"
        case .worldTraveler: return "purple"
        case .connector: return "orange"
        case .ambassador: return "red"
        case .communityLeader: return "gold"
        case .fiveStars: return "yellow"
        case .trusted: return "blue"
        case .expert: return "purple"
        case .earlyAdopter: return "pink"
        case .verified: return "green"
        case .helper: return "red"
        }
    }
    
    var requirements: String {
        switch self {
        case .explorer: return "Visita 10 países"
        case .globetrotter: return "Visita 25 países"  
        case .worldTraveler: return "Visita 50 países"
        case .connector: return "Haz 25 conexiones"
        case .ambassador: return "Haz 100 conexiones"
        case .communityLeader: return "Haz 500 conexiones"
        case .fiveStars: return "Mantén 4.8+ de rating"
        case .trusted: return "Recibe 50+ reviews"
        case .expert: return "Recibe 100+ reviews"
        case .earlyAdopter: return "Primeros 1000 usuarios"
        case .verified: return "Completa todas las verificaciones"
        case .helper: return "Ayuda a 50+ viajeros"
        }
    }
}

// MARK: - Travel Buddy Review System

struct TravelBuddyReview: Identifiable, Codable {
    var id: UUID = UUID()
    let reviewerId: String
    let reviewedUserId: String
    let tripId: String
    
    // Rating Components (1-5 stars each)
    var overallRating: Int
    var communicationRating: Int
    var reliabilityRating: Int
    var friendlinessRating: Int
    var safetyRating: Int
    
    // Written Review
    var reviewText: String
    var isRecommended: Bool
    
    // Context
    var tripDestination: String
    var tripDuration: Int // days
    var travelStyle: TravelStyle
    
    // Metadata
    var createdAt: Date = Date()
    var isVerified: Bool = false // Verified the trip actually happened
    var helpfulCount: Int = 0
    var reportCount: Int = 0
    
    var averageRating: Double {
        Double(overallRating + communicationRating + reliabilityRating + friendlinessRating + safetyRating) / 5.0
    }
}

// MARK: - Travel Matching System

struct TravelMatch: Identifiable, Codable {
    var id: UUID = UUID()
    let userId1: String
    let userId2: String
    let tripId1: String
    let tripId2: String
    
    // Compatibility Score (0-100)
    var compatibilityScore: Double = 0.0
    var scoreBreakdown: CompatibilityBreakdown
    
    // Match Status
    var status: MatchStatus = .pending
    var createdAt: Date = Date()
    var lastInteractionAt: Date?
    
    // Additional Context
    var sharedDestination: String
    var dateOverlap: Int // days of overlap
    var distanceKm: Double? // distance between users
    
    enum MatchStatus: String, Codable {
        case pending = "Pendiente"
        case mutual = "Mutuo"
        case expired = "Expirado"
        case declined = "Rechazado"
        case blocked = "Bloqueado"
    }
    
    init(userId1: String, userId2: String, tripId1: String, tripId2: String, scoreBreakdown: CompatibilityBreakdown, sharedDestination: String, dateOverlap: Int, distanceKm: Double?) {
        self.userId1 = userId1
        self.userId2 = userId2
        self.tripId1 = tripId1
        self.tripId2 = tripId2
        self.compatibilityScore = scoreBreakdown.totalScore
        self.scoreBreakdown = scoreBreakdown
        self.sharedDestination = sharedDestination
        self.dateOverlap = dateOverlap
        self.distanceKm = distanceKm
    }
}

struct CompatibilityBreakdown: Codable {
    var destinationMatch: Double = 0.0 // 0-40 points
    var dateOverlap: Double = 0.0 // 0-25 points  
    var travelStyle: Double = 0.0 // 0-15 points
    var ageCompatibility: Double = 0.0 // 0-10 points
    var languageMatch: Double = 0.0 // 0-5 points
    var interestOverlap: Double = 0.0 // 0-5 points
    
    var totalScore: Double {
        destinationMatch + dateOverlap + travelStyle + ageCompatibility + languageMatch + interestOverlap
    }
}

// MARK: - Connection Requests

struct ConnectionRequest: Identifiable, Codable {
    var id: UUID = UUID()
    let fromUserId: String
    let toUserId: String
    let tripId: String? // Optional: specific to a trip
    
    var message: String
    var requestType: RequestType = .travelBuddy
    var status: RequestStatus = .pending
    
    var createdAt: Date = Date()
    var respondedAt: Date?
    var expiresAt: Date // Auto-expire after 7 days
    
    enum RequestType: String, Codable {
        case travelBuddy = "Compañero de Viaje"
        case localMeetup = "Encuentro Local"
        case travelGroup = "Grupo de Viaje"
        case travelAdvice = "Consejo de Viaje"
    }
}

// MARK: - Phase 1 Simplified Models

/// Modelo simplificado para viajes visibles del usuario
struct VisibleTrip: Identifiable, Codable {
    var id: UUID = UUID()
    let userId: String
    var destination: String
    var destinationCountry: String
    var startDate: Date
    var endDate: Date
    var isVisible: Bool = true
    
    var durationDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }
    
    var isActive: Bool {
        let now = Date()
        return now >= startDate && now <= endDate
    }
    
    var isUpcoming: Bool {
        Date() < startDate
    }
}

/// Modelo simplificado para mensajes de chat
struct ChatMessage: Identifiable, Codable {
    var id: UUID = UUID()
    let senderId: String
    let receiverId: String
    var text: String
    var timestamp: Date = Date()
    var isRead: Bool = false
    
    var isFromCurrentUser: Bool {
        // Comparar con el ID del usuario actual
        // Por ahora retornamos false, se implementará con auth
        return false
    }
}

/// Modelo para publicaciones del feed comunitario
struct DestinationPost: Identifiable, Codable {
    var id: UUID = UUID()
    let authorId: String
    let authorName: String
    let authorImageURL: String?
    var destination: String
    var text: String
    var timestamp: Date = Date()
    var reactions: PostReactions = PostReactions()
    
    var characterCount: Int {
        text.count
    }
    
    var isValid: Bool {
        characterCount <= 140 && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

struct PostReactions: Codable {
    var heart: Int = 0
    var thumbsUp: Int = 0
    var plane: Int = 0
    
    var total: Int {
        heart + thumbsUp + plane
    }
}

/// Enum para tipos de reacción
enum ReactionType: String, CaseIterable {
    case heart = "❤️"
    case thumbsUp = "👍"
    case plane = "✈️"
    
    var icon: String {
        self.rawValue
    }
}

/// Modelo simplificado para relaciones sociales
struct SocialRelationship: Codable {
    var hasGreeted: Bool = false
    var isFollowing: Bool = false
    var isFollower: Bool = false
    var hasChat: Bool = false
    var greetedAt: Date?
    var followedAt: Date?
    
    var isMutual: Bool {
        hasGreeted || (isFollowing && isFollower)
    }
    
    var canChat: Bool {
        isMutual
    }
}

enum RequestStatus: String, Codable {
    case pending = "Pendiente"
    case accepted = "Aceptado"
    case declined = "Rechazado"
    case expired = "Expirado"
    case withdrawn = "Retirado"
}

// MARK: - Travel Group

struct TravelGroup: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var description: String
    var destinationName: String
    var startDate: Date
    var endDate: Date
    
    // Group Management
    var adminUserId: String
    var memberIds: Set<String> = []
    var invitedUserIds: Set<String> = []
    var maxMembers: Int = 6
    
    // Group Settings
    var isPublic: Bool = false
    var requiresApproval: Bool = true
    var allowsInvites: Bool = true
    
    // Group Preferences  
    var preferredBudget: SocialBudgetRange?
    var preferredAccommodation: SocialAccommodationType?
    var groupActivities: Set<TravelInterest> = []
    
    // Metadata
    var createdAt: Date = Date()
    var lastActivityAt: Date = Date()
    var imageURL: String?
    
    var currentMemberCount: Int {
        memberIds.count
    }
    
    var hasAvailableSlots: Bool {
        currentMemberCount < maxMembers
    }
    
    var isActive: Bool {
        endDate > Date()
    }
}