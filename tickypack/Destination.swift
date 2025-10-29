//
//  Destination.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import Foundation

enum Climate: String, CaseIterable, Codable {
    case tropical = "Tropical"
    case temperate = "Templado"
    case cold = "Frío"
    case arid = "Árido"
    case mediterranean = "Mediterráneo"
    
    var icon: String {
        switch self {
        case .tropical: return "sun.max.fill"
        case .temperate: return "cloud.sun.fill"
        case .cold: return "snow"
        case .arid: return "sun.dust.fill"
        case .mediterranean: return "sun.and.horizon.fill"
        }
    }
}

enum Budget: String, CaseIterable, Codable {
    case budget = "Económico"
    case moderate = "Moderado"
    case luxury = "Lujo"
    
    var icon: String {
        switch self {
        case .budget: return "dollarsign.circle.fill"
        case .moderate: return "dollarsign.circle"
        case .luxury: return "crown.fill"
        }
    }
    
    var range: String {
        switch self {
        case .budget: return "< 500€"
        case .moderate: return "500€ - 1500€"
        case .luxury: return "> 1500€"
        }
    }
}

// MARK: - Modelos para información detallada de destinos
struct CountryInfo: Codable {
    let capital: String
    let population: String
    let area: String
    let currency: String
    let languages: [String]
    let timeZone: String
    let politicalSituation: String
    let safetyLevel: SafetyLevel
    let visaRequirements: String
    let emergencyNumber: String
}

enum SafetyLevel: String, CaseIterable, Codable {
    case safe = "Seguro"
    case caution = "Precaución"
    case risk = "Alto Riesgo"
    
    var color: String {
        switch self {
        case .safe: return "green"
        case .caution: return "yellow"
        case .risk: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .safe: return "checkmark.shield.fill"
        case .caution: return "exclamationmark.shield.fill"
        case .risk: return "xmark.shield.fill"
        }
    }
}

struct WeatherInfo: Codable {
    let monthlyTemperatures: [String: String] // "Enero": "18°-25°C"
    let rainySeasons: [String]
    let clothingRecommendations: [String]
}

struct PackingSuggestion: Identifiable, Codable {
    let id = UUID()
    let item: String
    let category: String
    let reason: String
    let isEssential: Bool
    let specificToDestination: Bool
}

enum ContentReliability: String, CaseIterable, Codable {
    case low = "Baja"
    case medium = "Media"
    case high = "Alta"
    case verified = "Verificada"
    
    var color: String {
        switch self {
        case .low: return "red"
        case .medium: return "orange"
        case .high: return "green"
        case .verified: return "blue"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "exclamationmark.triangle"
        case .medium: return "info.circle"
        case .high: return "checkmark.circle"
        case .verified: return "checkmark.seal"
        }
    }
}

struct Destination: Identifiable, Codable {
    let id = UUID()
    var name: String
    var country: String
    var description: String
    var climate: Climate
    var budget: Budget
    var imageURL: String?
    var rating: Double
    var popularActivities: [String]
    var bestTimeToVisit: String
    var isFeatured: Bool = false
    var isBookmarked: Bool = false
    
    // Enhanced information for new features
    var countryInfo: CountryInfo?
    var weatherInfo: WeatherInfo?
    var packingSuggestions: [PackingSuggestion] = []
    var topAttractions: [String] = []
    var culturalTips: [String] = []
    var foodRecommendations: [String] = []
    var transportationTips: [String] = []
    
    // Map and location information
    var mapInfo: DestinationMapInfo?
    var wikiDataQID: String?
    
    // Enhanced metadata
    var lastUpdated: Date?
    var sourceReliability: ContentReliability = .medium
    
    var formattedLocation: String {
        return "\(name), \(country)"
    }
    
    init(name: String, country: String, description: String, climate: Climate, budget: Budget, rating: Double, popularActivities: [String], bestTimeToVisit: String, imageURL: String? = nil, isFeatured: Bool = false) {
        self.name = name
        self.country = country
        self.description = description
        self.climate = climate
        self.budget = budget
        self.rating = rating
        self.popularActivities = popularActivities
        self.bestTimeToVisit = bestTimeToVisit
        self.imageURL = imageURL
        self.isFeatured = isFeatured
    }
}
