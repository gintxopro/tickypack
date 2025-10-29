//
//  WikipediaModels.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import Foundation
import Combine
import MapKit

// MARK: - Language Support

enum SupportedLanguage: String, CaseIterable, Identifiable {
    case spanish = "es"
    case english = "en"
    case french = "fr"
    case german = "de"
    case portuguese = "pt"
    case italian = "it"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .spanish: return "Español"
        case .english: return "English"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .portuguese: return "Português"
        case .italian: return "Italiano"
        }
    }
    
    var flag: String {
        switch self {
        case .spanish: return "🇪🇸"
        case .english: return "🇺🇸"
        case .french: return "🇫🇷"
        case .german: return "🇩🇪"
        case .portuguese: return "🇵🇹"
        case .italian: return "🇮🇹"
        }
    }
    
    var wikipediaCode: String {
        return self.rawValue
    }
}

// MARK: - Wikipedia API Response Models

struct WikipediaSearchResponse: Codable {
    let query: WikipediaQuery?
}

struct WikipediaQuery: Codable {
    let pages: [String: WikipediaPage]
}

struct WikipediaPage: Codable, Identifiable {
    let pageid: Int?
    let title: String?
    let extract: String?
    let thumbnail: WikipediaThumbnail?
    let fullurl: String?
    let lang: String?
    
    var id: Int { pageid ?? 0 }
    
    var cleanExtract: String? {
        guard let extract = extract else { return nil }
        // Remove HTML tags if present
        return extract.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
    
    init(pageid: Int?, title: String?, extract: String?, thumbnail: WikipediaThumbnail?, fullurl: String?, lang: String?) {
        self.pageid = pageid
        self.title = title
        self.extract = extract
        self.thumbnail = thumbnail
        self.fullurl = fullurl
        self.lang = lang
    }
}

struct WikipediaThumbnail: Codable {
    let source: String
    let width: Int?
    let height: Int?
}

// MARK: - Travel Insurance Models

struct TravelInsuranceRecommendation: Identifiable, Codable {
    let id = UUID()
    let title: String
    let subtitle: String
    let benefits: [String]
    let ctaText: String
    let partnerName: String?
    let partnerLogoURL: String?
    let deepLinkURL: String
    let disclaimer: String
    let priority: InsurancePriority
    let targetRegions: [String] // ISO country codes
    let isVisible: Bool
    
    init(title: String, subtitle: String, benefits: [String], ctaText: String, partnerName: String? = nil, partnerLogoURL: String? = nil, deepLinkURL: String, disclaimer: String, priority: InsurancePriority = .medium, targetRegions: [String] = [], isVisible: Bool = true) {
        self.title = title
        self.subtitle = subtitle
        self.benefits = benefits
        self.ctaText = ctaText
        self.partnerName = partnerName
        self.partnerLogoURL = partnerLogoURL
        self.deepLinkURL = deepLinkURL
        self.disclaimer = disclaimer
        self.priority = priority
        self.targetRegions = targetRegions
        self.isVisible = isVisible
    }
}

enum InsurancePriority: String, CaseIterable, Codable {
    case low = "Bajo"
    case medium = "Medio"
    case high = "Alto"
    case critical = "Crítico"
    
    var color: String {
        switch self {
        case .low: return "gray"
        case .medium: return "blue"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "info.circle"
        case .medium: return "shield"
        case .high: return "shield.fill"
        case .critical: return "exclamationmark.shield.fill"
        }
    }
}

// MARK: - Map and POI Models

struct DestinationMapInfo: Codable {
    let coordinate: MapCoordinate
    let defaultSpan: MapSpan
    let featuredPOIs: [PointOfInterest]
    let wikiDataQID: String?
}

struct MapCoordinate: Codable {
    let latitude: Double
    let longitude: Double
    
    var clCoordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct MapSpan: Codable {
    let latitudeDelta: Double
    let longitudeDelta: Double
    
    var mkSpan: MKCoordinateSpan {
        return MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta)
    }
}

struct PointOfInterest: Identifiable, Codable {
    let id = UUID()
    let name: String
    let coordinate: MapCoordinate
    let category: POICategory
    let description: String?
    let imageURL: String?
    let rating: Double?
    let isRecommended: Bool
}

enum POICategory: String, CaseIterable, Codable {
    case monument = "Monumentos"
    case museum = "Museos"
    case restaurant = "Restaurantes"
    case park = "Parques"
    case shopping = "Compras"
    case transportation = "Transporte"
    case accommodation = "Alojamiento"
    case nightlife = "Vida Nocturna"
    
    var icon: String {
        switch self {
        case .monument: return "building.columns"
        case .museum: return "building.2.crop.circle"
        case .restaurant: return "fork.knife.circle"
        case .park: return "tree.circle"
        case .shopping: return "cart.circle"
        case .transportation: return "bus.circle"
        case .accommodation: return "bed.double.circle"
        case .nightlife: return "music.note.house"
        }
    }
    
    var color: String {
        switch self {
        case .monument: return "brown"
        case .museum: return "purple"
        case .restaurant: return "red"
        case .park: return "green"
        case .shopping: return "blue"
        case .transportation: return "orange"
        case .accommodation: return "indigo"
        case .nightlife: return "pink"
        }
    }
}

// MARK: - Destination Health & Climate Tips

struct DestinationTip: Identifiable, Codable {
    // Keep a stable identity for SwiftUI but don't attempt to decode it
    private let _id = UUID()
    var id: UUID { _id }
    let title: String
    let description: String
    let category: TipCategory
    let icon: String
    let priority: TipPriority
    let isLocationSpecific: Bool

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case category
        case icon
        case priority
        case isLocationSpecific
    }

    init(title: String, description: String, category: TipCategory, icon: String, priority: TipPriority = .medium, isLocationSpecific: Bool = true) {
        self.title = title
        self.description = description
        self.category = category
        self.icon = icon
        self.priority = priority
        self.isLocationSpecific = isLocationSpecific
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try container.decode(String.self, forKey: .title)
        self.description = try container.decode(String.self, forKey: .description)
        self.category = try container.decode(TipCategory.self, forKey: .category)
        self.icon = try container.decode(String.self, forKey: .icon)
        self.priority = try container.decodeIfPresent(TipPriority.self, forKey: .priority) ?? .medium
        self.isLocationSpecific = try container.decodeIfPresent(Bool.self, forKey: .isLocationSpecific) ?? true
        // _id remains a fresh UUID; we intentionally don't decode it to avoid the warning
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(category, forKey: .category)
        try container.encode(icon, forKey: .icon)
        try container.encode(priority, forKey: .priority)
        try container.encode(isLocationSpecific, forKey: .isLocationSpecific)
        // We do not encode the transient id
    }
}

enum TipCategory: String, CaseIterable, Codable {
    case health = "Salud"
    case climate = "Clima"
    case safety = "Seguridad"
    case culture = "Cultura"
    case transportation = "Transporte"
    case communication = "Comunicación"
    
    var color: String {
        switch self {
        case .health: return "red"
        case .climate: return "blue"
        case .safety: return "orange"
        case .culture: return "purple"
        case .transportation: return "green"
        case .communication: return "cyan"
        }
    }
}

enum TipPriority: Int, CaseIterable, Codable {
    case low = 0
    case medium = 1
    case high = 2
    case critical = 3
    
    var color: String {
        switch self {
        case .low: return "gray"
        case .medium: return "blue"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "info.circle"
        case .medium: return "exclamationmark.circle"
        case .high: return "exclamationmark.triangle"
        case .critical: return "exclamationmark.triangle.fill"
        }
    }
}

// MARK: - Cache Support

class CachedWikipediaPage: NSObject {
    let page: WikipediaPage
    let timestamp: Date
    private let expirationInterval: TimeInterval = 7 * 24 * 60 * 60 // 7 days
    
    init(page: WikipediaPage, timestamp: Date) {
        self.page = page
        self.timestamp = timestamp
    }
    
    var isExpired: Bool {
        Date().timeIntervalSince(timestamp) > expirationInterval
    }
}

// MARK: - Wikipedia Service

class WikipediaService: ObservableObject {
    static let shared = WikipediaService()
    
    @Published var isLoading = false
    @Published var selectedLanguage: SupportedLanguage = .spanish
    
    private let cache = NSCache<NSString, CachedWikipediaPage>()
    private let cacheExpirationInterval: TimeInterval = 7 * 24 * 60 * 60 // 7 days
    
    private init() {
        // Set default language based on device locale
        if let preferredLanguage = Locale.preferredLanguages.first?.prefix(2),
           let supportedLang = SupportedLanguage(rawValue: String(preferredLanguage)) {
            selectedLanguage = supportedLang
        }
    }
    
    func searchDestination(query: String, language: SupportedLanguage? = nil) async throws -> WikipediaPage? {
        let targetLanguage = language ?? selectedLanguage
        let cacheKey = "\(query)_\(targetLanguage.rawValue)" as NSString
        
        // Check cache first
        if let cachedPage = cache.object(forKey: cacheKey),
           !cachedPage.isExpired {
            return cachedPage.page
        }
        
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://\(targetLanguage.wikipediaCode).wikipedia.org/api/rest_v1/page/summary/\(encodedQuery)"
        
        guard let url = URL(string: urlString) else {
            // Try fallback languages
            return try await searchWithFallback(query: query, excludeLanguage: targetLanguage)
        }
        
        do {
            var request = URLRequest(url: url)
            request.setValue("TickyPack/1.0", forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = 10.0
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Check for HTTP errors
            if let httpResponse = response as? HTTPURLResponse,
               httpResponse.statusCode >= 400 {
                return try await searchWithFallback(query: query, excludeLanguage: targetLanguage)
            }
            
            var page = try JSONDecoder().decode(WikipediaPage.self, from: data)
            page = WikipediaPage(
                pageid: page.pageid,
                title: page.title,
                extract: page.extract,
                thumbnail: page.thumbnail,
                fullurl: page.fullurl,
                lang: targetLanguage.rawValue
            )
            
            // Cache the result
            let cachedPage = CachedWikipediaPage(page: page, timestamp: Date())
            cache.setObject(cachedPage, forKey: cacheKey)
            
            return page
        } catch {
            // Try fallback languages on error
            return try await searchWithFallback(query: query, excludeLanguage: targetLanguage)
        }
    }
    
    private func searchWithFallback(query: String, excludeLanguage: SupportedLanguage) async throws -> WikipediaPage? {
        let fallbackOrder: [SupportedLanguage] = [.english, .spanish, .french, .german, .portuguese, .italian]
        
        for language in fallbackOrder {
            if language == excludeLanguage { continue }
            
            let cacheKey = "\(query)_\(language.rawValue)" as NSString
            if let cachedPage = cache.object(forKey: cacheKey),
               !cachedPage.isExpired {
                return cachedPage.page
            }
            
            let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            let urlString = "https://\(language.wikipediaCode).wikipedia.org/api/rest_v1/page/summary/\(encodedQuery)"
            
            guard let url = URL(string: urlString) else { continue }
            
            do {
                var request = URLRequest(url: url)
                request.setValue("TickyPack/1.0", forHTTPHeaderField: "User-Agent")
                request.timeoutInterval = 8.0
                
                let (data, response) = try await URLSession.shared.data(for: request)
                
                if let httpResponse = response as? HTTPURLResponse,
                   httpResponse.statusCode < 400 {
                    var page = try JSONDecoder().decode(WikipediaPage.self, from: data)
                    page = WikipediaPage(
                        pageid: page.pageid,
                        title: page.title,
                        extract: page.extract,
                        thumbnail: page.thumbnail,
                        fullurl: page.fullurl,
                        lang: language.rawValue
                    )
                    
                    let cachedPage = CachedWikipediaPage(page: page, timestamp: Date())
                    cache.setObject(cachedPage, forKey: cacheKey)
                    
                    return page
                }
            } catch {
                continue // Try next language
            }
        }
        
        return nil // All fallbacks failed
    }
    
    func getTravelInsuranceRecommendation(for destination: String, userRegion: String = "ES") -> TravelInsuranceRecommendation? {
        // This would typically come from a backend service or configuration
        // For now, returning a default recommendation
        return TravelInsuranceRecommendation(
            title: "Seguro de Viaje Recomendado",
            subtitle: "Protégete durante tu viaje a \(destination)",
            benefits: [
                "Cobertura médica hasta 100.000€",
                "Cancelación y retrasos incluidos",
                "Asistencia 24/7 en tu idioma"
            ],
            ctaText: "Ver Ofertas",
            partnerName: "MundoSeguro",
            deepLinkURL: "https://partner.link/travel-insurance?dest=\(destination)&utm_source=tickypack",
            disclaimer: "*Condiciones aplicables. Consulta términos y condiciones.",
            priority: .high,
            targetRegions: ["ES", "PT", "AR", "MX", "CO"]
        )
    }
    
    func getDestinationTips(for destination: String, climate: Climate?) -> [DestinationTip] {
        var tips: [DestinationTip] = []
        
        // Tips básicos de salud
        tips.append(contentsOf: [
            DestinationTip(
                title: "Seguro de viaje",
                description: "Contrata un seguro médico que cubra gastos en el extranjero y repatriación si fuera necesario.",
                category: .health,
                icon: "cross.case.fill",
                priority: .high,
                isLocationSpecific: false
            ),
            DestinationTip(
                title: "Botiquín personal",
                description: "Lleva medicamentos básicos: analgésicos, antidiarreicos, tiritas, antiséptico.",
                category: .health,
                icon: "cross.fill",
                priority: .medium,
                isLocationSpecific: false
            ),
            DestinationTip(
                title: "Documentación médica",
                description: "Lleva recetas médicas traducidas y la cartilla de vacunación internacional.",
                category: .health,
                icon: "doc.text.fill",
                priority: .medium,
                isLocationSpecific: false
            )
        ])
        
        // Tips específicos según el clima
        if let climate = climate {
            switch climate {
            case .tropical:
                tips.append(contentsOf: [
                    DestinationTip(
                        title: "Protección contra mosquitos",
                        description: "Usa repelente con DEET, ropa de manga larga al amanecer/atardecer. Considera profilaxis para malaria si es necesario.",
                        category: .health,
                        icon: "shield.fill",
                        priority: .critical
                    ),
                    DestinationTip(
                        title: "Hidratación constante",
                        description: "Bebe agua embotellada frecuentemente. Evita hielo y agua del grifo. Consume sales minerales.",
                        category: .health,
                        icon: "drop.fill",
                        priority: .high
                    ),
                    DestinationTip(
                        title: "Protección solar extrema",
                        description: "Factor 50+ reaplicado cada 2 horas. Evita el sol entre 11:00-15:00. Usa sombrero y gafas UV.",
                        category: .climate,
                        icon: "sun.max.fill",
                        priority: .high
                    )
                ])
                
            case .cold:
                tips.append(contentsOf: [
                    DestinationTip(
                        title: "Prevención de hipotermia",
                        description: "Vístete por capas. Mantén extremidades secas y calientes. Reconoce síntomas de congelación.",
                        category: .health,
                        icon: "thermometer.snowflake",
                        priority: .critical
                    ),
                    DestinationTip(
                        title: "Cuidado de la piel",
                        description: "Usa cremas hidratantes y protector labial. El aire frío y seco puede causar grietas y quemaduras.",
                        category: .health,
                        icon: "face.dashed.fill",
                        priority: .medium
                    ),
                    DestinationTip(
                        title: "Calzado adecuado",
                        description: "Botas impermeables con buena tracción. Considera crampones si hay hielo. Calcetines de lana secos.",
                        category: .climate,
                        icon: "shoe.2.fill",
                        priority: .high
                    )
                ])
                
            case .arid:
                tips.append(contentsOf: [
                    DestinationTip(
                        title: "Hidratación extrema",
                        description: "Bebe agua antes de tener sed. Mínimo 3-4L diarios. Evita alcohol y cafeína excesiva.",
                        category: .health,
                        icon: "drop.triangle.fill",
                        priority: .critical
                    ),
                    DestinationTip(
                        title: "Protección de mucosas",
                        description: "Suero nasal para evitar sequedad. Gafas de sol para proteger ojos del polvo y arena.",
                        category: .health,
                        icon: "eye.fill",
                        priority: .medium
                    )
                ])
                
            case .mediterranean:
                tips.append(contentsOf: [
                    DestinationTip(
                        title: "Cuidado en actividades acuáticas",
                        description: "Protector solar resistente al agua. Cuidado con medusas y corrientes. Hidratación constante.",
                        category: .health,
                        icon: "figure.swimming",
                        priority: .medium
                    )
                ])
                
            case .temperate:
                tips.append(contentsOf: [
                    DestinationTip(
                        title: "Preparación para cambios climáticos",
                        description: "Lleva ropa para múltiples temperaturas. Paraguas o chubasquero siempre a mano.",
                        category: .climate,
                        icon: "cloud.rain.fill",
                        priority: .medium
                    )
                ])
            }
        }
        
        // Tips generales de seguridad y comunicación
        tips.append(contentsOf: [
            DestinationTip(
                title: "Comunicación de emergencia",
                description: "Aprende números de emergencia locales. Ten contactos de embajada/consulado. Informa tu itinerario a familiares.",
                category: .safety,
                icon: "phone.fill",
                priority: .high,
                isLocationSpecific: false
            ),
            DestinationTip(
                title: "Copias de documentos",
                description: "Fotocopia pasaporte, visa y documentos importantes. Guárdalos separados de los originales.",
                category: .safety,
                icon: "doc.on.doc.fill",
                priority: .medium,
                isLocationSpecific: false
            ),
            DestinationTip(
                title: "Dinero y tarjetas",
                description: "Diversifica: efectivo en varias ubicaciones, múltiples tarjetas. Informa al banco sobre tu viaje.",
                category: .safety,
                icon: "creditcard.fill",
                priority: .medium,
                isLocationSpecific: false
            )
        ])
        
        return tips.sorted { $0.priority.rawValue > $1.priority.rawValue }
    }
}
