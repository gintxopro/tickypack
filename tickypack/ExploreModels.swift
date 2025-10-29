//
//  ExploreModels.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import Foundation
import Combine

// MARK: - Travel Inspiration Models

struct TravelInspiration: Identifiable, Codable {
    var id = UUID()
    let title: String
    let destination: String
    let country: String
    let continent: String
    let description: String
    let category: InspirationCategory
    let imageURL: String?
    let bestTimeToVisit: String
    let duration: String // e.g. "3-5 days", "1 week", "2 weeks"
    let budgetRange: BudgetRange
    let highlights: [String]
    var isBookmarked: Bool = false
    let rating: Double // 1.0 - 5.0
    let experienceType: ExperienceType
}

enum InspirationCategory: String, CaseIterable, Identifiable, Codable {
    case adventure = "adventure"
    case culture = "culture"
    case nature = "nature"
    case relaxation = "relaxation"
    case urban = "urban"
    case food = "food"
    case romance = "romance"
    case family = "family"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .adventure: return "Aventura"
        case .culture: return "Cultura"
        case .nature: return "Naturaleza"
        case .relaxation: return "Relajación"
        case .urban: return "Urbano"
        case .food: return "Gastronomía"
        case .romance: return "Romance"
        case .family: return "Familia"
        }
    }
    
    var icon: String {
        switch self {
        case .adventure: return "mountain.2"
        case .culture: return "building.columns"
        case .nature: return "leaf"
        case .relaxation: return "sun.max"
        case .urban: return "building.2"
        case .food: return "fork.knife"
        case .romance: return "heart"
        case .family: return "figure.2.and.child.holdinghands"
        }
    }
    
    var color: String {
        switch self {
        case .adventure: return "orange"
        case .culture: return "purple"
        case .nature: return "green"
        case .relaxation: return "blue"
        case .urban: return "gray"
        case .food: return "red"
        case .romance: return "pink"
        case .family: return "yellow"
        }
    }
}

enum BudgetRange: String, CaseIterable, Codable {
    case budget = "budget"
    case midRange = "midRange"
    case luxury = "luxury"
    
    var displayName: String {
        switch self {
        case .budget: return "Económico"
        case .midRange: return "Medio"
        case .luxury: return "Lujo"
        }
    }
    
    var symbol: String {
        switch self {
        case .budget: return "€"
        case .midRange: return "€€"
        case .luxury: return "€€€"
        }
    }
    
    var color: String {
        switch self {
        case .budget: return "green"
        case .midRange: return "orange"
        case .luxury: return "red"
        }
    }
}

enum ExperienceType: String, CaseIterable, Codable {
    case weekend = "weekend"
    case week = "week"
    case extended = "extended"
    
    var displayName: String {
        switch self {
        case .weekend: return "Fin de Semana"
        case .week: return "Una Semana"
        case .extended: return "Viaje Largo"
        }
    }
}

// MARK: - Travel Recommendation Models

struct TravelRecommendation: Identifiable, Codable {
    var id = UUID()
    let title: String
    let location: String
    let description: String
    let category: RecommendationCategory
    let estimatedDuration: String?
    let priceRange: PriceRange?
    let tags: [String]
    let rating: Double?
    var isBookmarked: Bool = false
}

enum RecommendationCategory: String, CaseIterable, Identifiable, Codable {
    case monument = "Monumentos"
    case restaurant = "Restaurantes"
    case activity = "Actividades"
    case nature = "Naturaleza"
    case culture = "Cultura"
    case shopping = "Compras"
    case nightlife = "Vida Nocturna"
    case wellness = "Bienestar"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .monument: return "building.columns"
        case .restaurant: return "fork.knife"
        case .activity: return "figure.run"
        case .nature: return "leaf"
        case .culture: return "theatermasks"
        case .shopping: return "bag"
        case .nightlife: return "moon.stars"
        case .wellness: return "heart"
        }
    }
}

enum PriceRange: String, CaseIterable, Codable {
    case free = "Gratis"
    case budget = "€"
    case moderate = "€€"
    case expensive = "€€€"
    case luxury = "€€€€"
}

// MARK: - Recommendation Engine

class RecommendationEngine {
    static let shared = RecommendationEngine()
    
    private init() {}
    
    private let sampleRecommendations: [TravelRecommendation] = [
        TravelRecommendation(
            title: "Sagrada Família",
            location: "Barcelona",
            description: "Visita la obra maestra de Gaudí, una basílica única en el mundo con arquitectura impresionante",
            category: .monument,
            estimatedDuration: "2-3 horas",
            priceRange: .moderate,
            tags: ["Gaudí", "Arquitectura", "Religión", "UNESCO"],
            rating: 4.8
        ),
        TravelRecommendation(
            title: "Park Güell",
            location: "Barcelona",
            description: "Un parque público con jardines y elementos arquitectónicos únicos de Antoni Gaudí",
            category: .nature,
            estimatedDuration: "3-4 horas",
            priceRange: .budget,
            tags: ["Gaudí", "Parque", "Arte", "Vistas"],
            rating: 4.6
        ),
        TravelRecommendation(
            title: "Museo del Prado",
            location: "Madrid",
            description: "Una de las galerías de arte más importantes del mundo con obras maestras españolas",
            category: .culture,
            estimatedDuration: "2-4 horas",
            priceRange: .budget,
            tags: ["Arte", "Historia", "Velázquez", "Goya"],
            rating: 4.7
        ),
        TravelRecommendation(
            title: "Alhambra",
            location: "Granada",
            description: "Complejo palaciego y fortaleza que muestra la mejor arquitectura islámica de España",
            category: .monument,
            estimatedDuration: "4-6 horas",
            priceRange: .moderate,
            tags: ["UNESCO", "Arquitectura", "Historia", "Jardines"],
            rating: 4.9
        ),
        TravelRecommendation(
            title: "Mercado de la Boquería",
            location: "Barcelona",
            description: "Mercado icónico con productos frescos locales y comida tradicional catalana",
            category: .restaurant,
            estimatedDuration: "1-2 horas",
            priceRange: .budget,
            tags: ["Comida Local", "Mercado", "Tapas", "Frutas"],
            rating: 4.4
        ),
        TravelRecommendation(
            title: "Camino de Santiago",
            location: "Santiago de Compostela",
            description: "Ruta de peregrinación histórica con paisajes impresionantes y cultura local",
            category: .activity,
            estimatedDuration: "1-4 semanas",
            priceRange: .budget,
            tags: ["Senderismo", "Historia", "Espiritualidad", "Naturaleza"],
            rating: 4.8
        )
    ]
    
    func getRecommendationsFor(destinations: [String]) -> [TravelRecommendation] {
        if destinations.isEmpty {
            return []
        }
        
        // Filter recommendations based on destinations
        let filtered = sampleRecommendations.filter { recommendation in
            destinations.contains { destination in
                recommendation.location.lowercased().contains(destination.lowercased()) ||
                destination.lowercased().contains(recommendation.location.lowercased())
            }
        }
        
        // If no matches found for specific destinations, return a sample of all recommendations
        return filtered.isEmpty ? Array(sampleRecommendations.shuffled().prefix(3)) : filtered
    }
    
    func getAllRecommendations() -> [TravelRecommendation] {
        return sampleRecommendations
    }
}

// MARK: - Travel Inspiration Engine

class TravelInspirationEngine: ObservableObject {
    @Published var inspirations: [TravelInspiration] = []
    static let shared = TravelInspirationEngine()
    
    private init() {
        self.inspirations = globalInspirations
    }
    
    // Global travel inspirations from around the world
    private let globalInspirations: [TravelInspiration] = [
        // EUROPE
        TravelInspiration(
            title: "Magia del Atardecer en Santorini",
            destination: "Santorini",
            country: "Grecia",
            continent: "Europa",
            description: "Vive atardeceres impresionantes, edificios blancos y aguas cristalinas en este paraíso griego",
            category: .romance,
            imageURL: nil,
            bestTimeToVisit: "Abril - Octubre",
            duration: "4-6 días",
            budgetRange: .midRange,
            highlights: ["Atardecer en Oia", "Cúpulas Azules", "Cata de Vinos", "Playas Volcánicas"],
            rating: 4.9,
            experienceType: .weekend
        ),
        TravelInspiration(
            title: "Aventura Alpina Suiza",
            destination: "Zermatt",
            country: "Suiza",
            continent: "Europa",
            description: "Esquía en pistas legendarias, camina por senderos de montaña y contempla el icónico Matterhorn",
            category: .adventure,
            imageURL: nil,
            bestTimeToVisit: "Diciembre - Marzo, Junio - Septiembre",
            duration: "1 semana",
            budgetRange: .luxury,
            highlights: ["Vistas del Matterhorn", "Gornergrat Railway", "Esquí Alpino", "Senderismo de Montaña"],
            rating: 4.8,
            experienceType: .week
        ),
        TravelInspiration(
            title: "Cuento de Hadas en Praga",
            destination: "Praga",
            country: "República Checa",
            continent: "Europa",
            description: "Pasea por calles medievales, admira la arquitectura gótica y disfruta de cerveza de clase mundial",
            category: .culture,
            imageURL: nil,
            bestTimeToVisit: "Marzo - Mayo, Septiembre - Noviembre",
            duration: "3-4 días",
            budgetRange: .budget,
            highlights: ["Castillo de Praga", "Puente de Carlos", "Plaza de la Ciudad Vieja", "Cerveza Checa"],
            rating: 4.7,
            experienceType: .weekend
        ),
        TravelInspiration(
            title: "Fiordos Noruegos Épicos",
            destination: "Geiranger",
            country: "Noruega",
            continent: "Europa",
            description: "Navega por fiordos dramáticos, cascadas espectaculares y paisajes de ensueño",
            category: .nature,
            imageURL: nil,
            bestTimeToVisit: "Mayo - Septiembre",
            duration: "1 semana",
            budgetRange: .luxury,
            highlights: ["Fiordo de Geiranger", "Cascadas", "Aurora Boreal", "Cruceros Escénicos"],
            rating: 4.9,
            experienceType: .week
        ),
        
        // ASIA
        TravelInspiration(
            title: "Sueños de Neón en Tokio",
            destination: "Tokio",
            country: "Japón",
            continent: "Asia",
            description: "Sumérgete en paisajes urbanos futuristas, templos antiguos y gastronomía increíble",
            category: .urban,
            imageURL: nil,
            bestTimeToVisit: "Marzo - Mayo, Octubre - Noviembre",
            duration: "1-2 semanas",
            budgetRange: .midRange,
            highlights: ["Cruce de Shibuya", "Visitas a Templos", "Sushi Omakase", "Flores de Cerezo"],
            rating: 4.9,
            experienceType: .extended
        ),
        TravelInspiration(
            title: "Escape Tropical en Bali",
            destination: "Ubud",
            country: "Indonesia",
            continent: "Asia",
            description: "Encuentra la paz en terrazas de arroz, templos antiguos y retiros de lujo",
            category: .relaxation,
            imageURL: nil,
            bestTimeToVisit: "Abril - Octubre",
            duration: "1 semana",
            budgetRange: .budget,
            highlights: ["Terrazas de Arroz", "Templos", "Tratamientos de Spa", "Bosque de Monos"],
            rating: 4.6,
            experienceType: .week
        ),
        TravelInspiration(
            title: "Trekking en el Himalaya",
            destination: "Campo Base Everest",
            country: "Nepal",
            continent: "Asia",
            description: "Desafíate con trekking de alta altitud y vistas impresionantes de montaña",
            category: .adventure,
            imageURL: nil,
            bestTimeToVisit: "Septiembre - Noviembre, Marzo - Mayo",
            duration: "2-3 semanas",
            budgetRange: .budget,
            highlights: ["Vistas de Montaña", "Pueblos Locales", "Alta Altitud", "Cultura Budista"],
            rating: 4.8,
            experienceType: .extended
        ),
        TravelInspiration(
            title: "Templos de Angkor",
            destination: "Siem Reap",
            country: "Camboya",
            continent: "Asia",
            description: "Explora el complejo de templos más grande del mundo con amanecer mágico",
            category: .culture,
            imageURL: nil,
            bestTimeToVisit: "Noviembre - Marzo",
            duration: "3-5 días",
            budgetRange: .budget,
            highlights: ["Angkor Wat", "Amanecer", "Templos Antiguos", "Historia Khmer"],
            rating: 4.8,
            experienceType: .weekend
        ),
        
        // AFRICA
        TravelInspiration(
            title: "Safari en el Serengeti",
            destination: "Parque Nacional Serengeti",
            country: "Tanzania",
            continent: "África",
            description: "Presencia la Gran Migración y vida salvaje increíble en su hábitat natural",
            category: .nature,
            imageURL: nil,
            bestTimeToVisit: "Junio - Octubre",
            duration: "1-2 semanas",
            budgetRange: .luxury,
            highlights: ["Gran Migración", "Los Cinco Grandes", "Globos Aerostáticos", "Cultura Masai"],
            rating: 4.9,
            experienceType: .extended
        ),
        TravelInspiration(
            title: "Viaje Sensorial a Marrakech",
            destination: "Marrakech",
            country: "Marruecos",
            continent: "África",
            description: "Piérdete en zocos vibrantes, prueba sabores exóticos y relájate en riads tradicionales",
            category: .culture,
            imageURL: nil,
            bestTimeToVisit: "Octubre - Abril",
            duration: "4-6 días",
            budgetRange: .midRange,
            highlights: ["Zocos de la Medina", "Jardín Majorelle", "Cocina de Tagine", "Excursión al Desierto"],
            rating: 4.5,
            experienceType: .weekend
        ),
        TravelInspiration(
            title: "Cataratas Victoria",
            destination: "Livingstone",
            country: "Zambia",
            continent: "África",
            description: "Una de las cascadas más espectaculares del mundo con actividades de aventura",
            category: .adventure,
            imageURL: nil,
            bestTimeToVisit: "Abril - Junio",
            duration: "3-5 días",
            budgetRange: .midRange,
            highlights: ["Cataratas Victoria", "Bungee Jumping", "Rafting", "Sunset Cruise"],
            rating: 4.7,
            experienceType: .weekend
        ),
        
        // AMERICAS
        TravelInspiration(
            title: "Desierto de la Patagonia",
            destination: "Torres del Paine",
            country: "Chile",
            continent: "Sudamérica",
            description: "Explora naturaleza pristina, picos dramáticos y lagos alimentados por glaciares",
            category: .adventure,
            imageURL: nil,
            bestTimeToVisit: "Noviembre - Marzo",
            duration: "1-2 semanas",
            budgetRange: .midRange,
            highlights: ["Torres del Paine", "Trekking en Glaciares", "Observación de Vida Salvaje", "Cielos Estrellados"],
            rating: 4.8,
            experienceType: .extended
        ),
        TravelInspiration(
            title: "Energía de Nueva York",
            destination: "Manhattan",
            country: "Estados Unidos",
            continent: "Norteamérica",
            description: "Vive la ciudad que nunca duerme con espectáculos de clase mundial, museos y comida",
            category: .urban,
            imageURL: nil,
            bestTimeToVisit: "Abril - Junio, Septiembre - Noviembre",
            duration: "4-6 días",
            budgetRange: .luxury,
            highlights: ["Espectáculos de Broadway", "Central Park", "Museos", "Escena Gastronómica"],
            rating: 4.7,
            experienceType: .weekend
        ),
        TravelInspiration(
            title: "Pura Vida en Costa Rica",
            destination: "Manuel Antonio",
            country: "Costa Rica",
            continent: "Centroamérica",
            description: "Combina playas pristinas, aventuras en la selva e increíble biodiversidad",
            category: .nature,
            imageURL: nil,
            bestTimeToVisit: "Diciembre - Abril",
            duration: "1 semana",
            budgetRange: .midRange,
            highlights: ["Tiempo de Playa", "Tirolinas", "Observación de Vida Salvaje", "Vistas de Volcanes"],
            rating: 4.6,
            experienceType: .week
        ),
        TravelInspiration(
            title: "Machu Picchu Místico",
            destination: "Cusco",
            country: "Perú",
            continent: "Sudamérica",
            description: "Descubre la ciudadela inca perdida y la rica cultura andina",
            category: .culture,
            imageURL: nil,
            bestTimeToVisit: "Mayo - Septiembre",
            duration: "1 semana",
            budgetRange: .midRange,
            highlights: ["Machu Picchu", "Camino Inca", "Cultura Quechua", "Valle Sagrado"],
            rating: 4.9,
            experienceType: .week
        ),
        
        // OCEANIA
        TravelInspiration(
            title: "Gran Barrera de Coral",
            destination: "Cairns",
            country: "Australia",
            continent: "Oceanía",
            description: "Bucea en el sistema de arrecifes de coral más grande del mundo y descubre el paraíso marino",
            category: .nature,
            imageURL: nil,
            bestTimeToVisit: "Mayo - Octubre",
            duration: "1 semana",
            budgetRange: .midRange,
            highlights: ["Buceo en Arrecife", "Islas Tropicales", "Vida Marina", "Selva Tropical"],
            rating: 4.8,
            experienceType: .week
        ),
        TravelInspiration(
            title: "Paraíso en las Maldivas",
            destination: "Atolón de Malé",
            country: "Maldivas",
            continent: "Asia",
            description: "Lujo supremo en villas sobre el agua rodeadas de lagunas cristalinas",
            category: .relaxation,
            imageURL: nil,
            bestTimeToVisit: "Noviembre - Abril",
            duration: "5-7 días",
            budgetRange: .luxury,
            highlights: ["Villas sobre el Agua", "Snorkel", "Tratamientos de Spa", "Playas Privadas"],
            rating: 4.9,
            experienceType: .weekend
        ),
        TravelInspiration(
            title: "Aventura en Nueva Zelanda",
            destination: "Queenstown",
            country: "Nueva Zelanda",
            continent: "Oceanía",
            description: "Capital mundial de la aventura con paisajes cinematográficos",
            category: .adventure,
            imageURL: nil,
            bestTimeToVisit: "Diciembre - Febrero",
            duration: "1-2 semanas",
            budgetRange: .midRange,
            highlights: ["Bungee Jumping", "Milford Sound", "Paisajes de LOTR", "Deportes Extremos"],
            rating: 4.8,
            experienceType: .extended
        )
    ]
    
    func getAllInspirations() -> [TravelInspiration] {
        return globalInspirations.shuffled()
    }
    
    func getInspirations(for category: InspirationCategory) -> [TravelInspiration] {
        return globalInspirations.filter { $0.category == category }
    }
    
    func getInspirations(for continent: String) -> [TravelInspiration] {
        return globalInspirations.filter { $0.continent == continent }
    }
    
    func getInspirations(for budgetRange: BudgetRange) -> [TravelInspiration] {
        return globalInspirations.filter { $0.budgetRange == budgetRange }
    }
    
    func getInspirations(for experienceType: ExperienceType) -> [TravelInspiration] {
        return globalInspirations.filter { $0.experienceType == experienceType }
    }
    
    func getRandomInspirations(count: Int = 12) -> [TravelInspiration] {
        return Array(globalInspirations.shuffled().prefix(count))
    }
    
    func getFeaturedInspirations() -> [TravelInspiration] {
        return globalInspirations.filter { $0.rating >= 4.7 }.shuffled()
    }
}
