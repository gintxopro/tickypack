//
//  DataStore.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import Foundation
import Combine

@MainActor
class DataStore: ObservableObject {
    @Published var trips: [Trip] = []
    @Published var destinations: [Destination] = []
    
    // User stats
    @Published var userLevel: Int = 5
    @Published var completedTrips: Int = 12
    @Published var totalPackingAccuracy: Double = 0.85
    @Published var achievements: [String] = ["First Trip", "Packing Master", "World Explorer"]
    
    static let shared = DataStore()
    
    init() {
        loadSampleData()
    }
    
    private func loadSampleData() {
        // Sample trips
        let calendar = Calendar.current
        let now = Date()
        
        // Próximo viaje - Barcelona
        var barcelona = Trip(
            name: "Fin de Semana en Barcelona",
            destination: "Barcelona",
            startDate: calendar.date(byAdding: .day, value: 5, to: now)!,
            endDate: calendar.date(byAdding: .day, value: 7, to: now)!,
            type: .vacation
        )
        // Simular progreso en checklist
        barcelona.checklist[0].isCompleted = true
        barcelona.checklist[1].isCompleted = true
        barcelona.checklist[2].isCompleted = true
        
        // Viaje a París
        let paris = Trip(
            name: "Viaje Romántico",
            destination: "París",
            startDate: calendar.date(byAdding: .day, value: 15, to: now)!,
            endDate: calendar.date(byAdding: .day, value: 20, to: now)!,
            type: .romantic
        )
        
        // Viaje de negocios
        var tokyo = Trip(
            name: "Conferencia Tecnológica",
            destination: "Tokio",
            startDate: calendar.date(byAdding: .day, value: 30, to: now)!,
            endDate: calendar.date(byAdding: .day, value: 35, to: now)!,
            type: .business
        )
        // Más progreso
        for i in 0..<6 {
            if i < tokyo.checklist.count {
                tokyo.checklist[i].isCompleted = true
            }
        }
        
        // Viaje de aventura
        let nepal = Trip(
            name: "Trekking en Nepal",
            destination: "Katmandú",
            startDate: calendar.date(byAdding: .month, value: 2, to: now)!,
            endDate: calendar.date(byAdding: .month, value: 2, to: calendar.date(byAdding: .day, value: 14, to: now)!)!,
            type: .adventure
        )
        
        trips = [barcelona, paris, tokyo, nepal].sorted { $0.startDate < $1.startDate }
        
        // Sample destinations
        destinations = [
            createSantoriniDestination(),
            createBaliDestination(),
            createIstanbulDestination(),
            createReykjavikDestination(),
            createMarrakechDestination(),
            createRomeDestination()
        ]
    }
    
    // MARK: - Trip Management
    func addTrip(_ trip: Trip) {
        trips.append(trip)
        trips.sort { $0.startDate < $1.startDate }
    }
    
    func updateTrip(_ trip: Trip) {
        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[index] = trip
        }
    }
    
    func deleteTrip(_ trip: Trip) {
        trips.removeAll { $0.id == trip.id }
    }
    
    // MARK: - Event Management
    func addEvent(_ event: TripEvent, to trip: Trip) {
        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[index].events.append(event)
            // Ordenar eventos por fecha
            trips[index].events.sort { $0.date < $1.date }
        }
    }
    
    func updateEvent(_ event: TripEvent, in trip: Trip) {
        if let tripIndex = trips.firstIndex(where: { $0.id == trip.id }),
           let eventIndex = trips[tripIndex].events.firstIndex(where: { $0.id == event.id }) {
            trips[tripIndex].events[eventIndex] = event
            // Reordenar eventos después de actualizar
            trips[tripIndex].events.sort { $0.date < $1.date }
        }
    }
    
    func deleteEvent(_ event: TripEvent, from trip: Trip) {
        if let tripIndex = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[tripIndex].events.removeAll { $0.id == event.id }
        }
    }
    
    func toggleEventCompletion(_ event: TripEvent, in trip: Trip) {
        if let tripIndex = trips.firstIndex(where: { $0.id == trip.id }),
           let eventIndex = trips[tripIndex].events.firstIndex(where: { $0.id == event.id }) {
            trips[tripIndex].events[eventIndex].isCompleted.toggle()
        }
    }
    
    // MARK: - Destination Management
    func toggleBookmark(for destination: Destination) {
        if let index = destinations.firstIndex(where: { $0.id == destination.id }) {
            destinations[index].isBookmarked.toggle()
        }
    }
    
    // MARK: - User Stats
    func getUserLevelTitle() -> String {
        switch userLevel {
        case 1...2: return "Novato"
        case 3...5: return "Viajero"
        case 6...10: return "Explorador"
        case 11...20: return "Aventurero"
        default: return "Maestro Viajero"
        }
    }
    
    func getNextLevelProgress() -> Double {
        let currentLevelTrips = (userLevel - 1) * 3
        let nextLevelTrips = userLevel * 3
        let progress = Double(completedTrips - currentLevelTrips) / Double(nextLevelTrips - currentLevelTrips)
        return max(0, min(1, progress))
    }
    
    // MARK: - Destinos con información detallada
    private func createSantoriniDestination() -> Destination {
        var destination = Destination(
            name: "Santorini",
            country: "Grecia",
            description: "Isla paradisíaca con vistas espectaculares al mar Egeo y atardeceres inolvidables.",
            climate: .mediterranean,
            budget: .luxury,
            rating: 4.8,
            popularActivities: ["Atardeceres", "Playas", "Arquitectura", "Gastronomía"],
            bestTimeToVisit: "Abril - Octubre",
            isFeatured: true
        )
        
        destination.countryInfo = CountryInfo(
            capital: "Atenas",
            population: "10.4 millones",
            area: "131,957 km²",
            currency: "Euro (€)",
            languages: ["Griego"],
            timeZone: "EET (UTC+2)",
            politicalSituation: "Democracia parlamentaria estable, miembro de la UE",
            safetyLevel: .safe,
            visaRequirements: "No se requiere visa para ciudadanos de la UE",
            emergencyNumber: "112"
        )
        
        destination.weatherInfo = WeatherInfo(
            monthlyTemperatures: [
                "Enero": "8°-12°C", "Febrero": "9°-13°C", "Marzo": "11°-16°C",
                "Abril": "15°-20°C", "Mayo": "19°-24°C", "Junio": "24°-28°C",
                "Julio": "26°-30°C", "Agosto": "26°-30°C", "Septiembre": "22°-27°C",
                "Octubre": "18°-22°C", "Noviembre": "14°-18°C", "Diciembre": "10°-14°C"
            ],
            rainySeasons: ["Noviembre - Febrero"],
            clothingRecommendations: ["Ropa ligera en verano", "Chaqueta ligera para las noches", "Calzado cómodo para caminar", "Traje de baño"]
        )
        
        destination.packingSuggestions = [
            PackingSuggestion(item: "Protector solar SPF50+", category: "Salud", reason: "Sol intenso del Mediterráneo", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Sombrero", category: "Accesorios", reason: "Protección solar adicional", isEssential: false, specificToDestination: true),
            PackingSuggestion(item: "Sandalias", category: "Calzado", reason: "Cómodas para caminar en piedra volcánica", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Cámara", category: "Electrónicos", reason: "Para capturar los famosos atardeceres", isEssential: false, specificToDestination: true)
        ]
        
        destination.topAttractions = [
            "Oia - Famosa por sus atardeceres",
            "Fira - Capital con vistas espectaculares",
            "Red Beach - Playa de arena roja",
            "Ancient Akrotiri - Sitio arqueológico",
            "Santo Wines - Bodega con vistas al volcán"
        ]
        
        destination.culturalTips = [
            "Los griegos suelen cenar tarde, después de las 9 PM",
            "Es costumbre saludar con 'Yamas' al brindar",
            "Las iglesias requieren vestimenta modesta",
            "La siesta es común entre 2-5 PM, muchos negocios cierran"
        ]
        
        destination.foodRecommendations = [
            "Moussaka - Plato tradicional griego",
            "Fava - Especialidad local de Santorini",
            "Vino Assyrtiko - Vino blanco local único",
            "Baklava - Postre dulce con miel y nueces"
        ]
        
        destination.transportationTips = [
            "Alquilar un ATV es la forma más divertida de moverse",
            "Los autobuses conectan los pueblos principales",
            "Taxi desde el aeropuerto cuesta €25-35",
            "Caminar entre Fira y Oia toma 2-3 horas"
        ]
        
        return destination
    }
    
    private func createBaliDestination() -> Destination {
        var destination = Destination(
            name: "Bali",
            country: "Indonesia",
            description: "Destino tropical perfecto para relajación y aventura con templos ancestrales.",
            climate: .tropical,
            budget: .moderate,
            rating: 4.7,
            popularActivities: ["Surf", "Templos", "Yoga", "Naturaleza"],
            bestTimeToVisit: "Mayo - Septiembre",
            isFeatured: true
        )
        
        destination.countryInfo = CountryInfo(
            capital: "Yakarta",
            population: "273.5 millones",
            area: "1,904,569 km²",
            currency: "Rupia Indonesia (IDR)",
            languages: ["Bahasa Indonesia", "Balinés"],
            timeZone: "WITA (UTC+8)",
            politicalSituation: "República democrática estable",
            safetyLevel: .caution,
            visaRequirements: "Visa al llegar para la mayoría de nacionalidades",
            emergencyNumber: "112"
        )
        
        destination.weatherInfo = WeatherInfo(
            monthlyTemperatures: [
                "Enero": "24°-30°C", "Febrero": "24°-30°C", "Marzo": "24°-31°C",
                "Abril": "25°-31°C", "Mayo": "25°-31°C", "Junio": "24°-30°C",
                "Julio": "23°-29°C", "Agosto": "23°-29°C", "Septiembre": "24°-30°C",
                "Octubre": "25°-31°C", "Noviembre": "25°-32°C", "Diciembre": "24°-31°C"
            ],
            rainySeasons: ["Octubre - Marzo"],
            clothingRecommendations: ["Ropa ligera y transpirable", "Impermeable para temporada de lluvias", "Ropa modesta para templos", "Repelente de mosquitos"]
        )
        
        destination.packingSuggestions = [
            PackingSuggestion(item: "Repelente de mosquitos", category: "Salud", reason: "Prevención de dengue y malaria", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Sarong", category: "Ropa", reason: "Requerido para entrar a templos", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Casco de motocicleta", category: "Accesorios", reason: "Si planeas alquilar scooter", isEssential: false, specificToDestination: true)
        ]
        
        destination.topAttractions = [
            "Tanah Lot - Templo sobre el mar",
            "Ubud - Centro cultural y de yoga",
            "Monte Batur - Volcán activo para trekking",
            "Uluwatu - Templo en acantilado",
            "Tegallalang - Terrazas de arroz"
        ]
        
        destination.culturalTips = [
            "Nunca apuntes con el pie hacia alguien o hacia templos",
            "La mano izquierda se considera impura",
            "Cúbrete en templos y lugares sagrados",
            "El regateo es común en mercados"
        ]
        
        destination.foodRecommendations = [
            "Nasi Goreng - Arroz frito indonesio",
            "Gado-gado - Ensalada con salsa de maní",
            "Rendang - Curry de carne especiado",
            "Es Campur - Postre helado con frutas"
        ]
        
        return destination
    }
    
    private func createIstanbulDestination() -> Destination {
        var destination = Destination(
            name: "Estambul",
            country: "Turquía",
            description: "Ciudad donde se encuentran Europa y Asia, rica en historia y cultura.",
            climate: .temperate,
            budget: .budget,
            rating: 4.5,
            popularActivities: ["Historia", "Mezquitas", "Bazares", "Cruceros"],
            bestTimeToVisit: "Abril - Junio, Sep - Nov"
        )
        
        destination.countryInfo = CountryInfo(
            capital: "Ankara",
            population: "84.3 millones",
            area: "783,356 km²",
            currency: "Lira Turca (TRY)",
            languages: ["Turco"],
            timeZone: "TRT (UTC+3)",
            politicalSituation: "República presidencial",
            safetyLevel: .caution,
            visaRequirements: "e-Visa requerida para la mayoría de nacionalidades",
            emergencyNumber: "112"
        )
        
        destination.topAttractions = [
            "Hagia Sophia - Antigua iglesia bizantina",
            "Mezquita Azul - Arquitectura otomana",
            "Gran Bazar - Mercado histórico",
            "Palacio Topkapi - Antigua residencia imperial",
            "Bósforo - Estrecho que separa Europa y Asia"
        ]
        
        destination.culturalTips = [
            "Quítate los zapatos al entrar a mezquitas",
            "Las mujeres deben cubrirse la cabeza en mezquitas",
            "El té turco es una tradición importante",
            "Los viernes son días sagrados musulmanes"
        ]
        
        destination.foodRecommendations = [
            "Döner Kebab - Carne asada en pan",
            "Baklava - Dulce con hojaldre y miel",
            "Pescado en sándwich - Especialidad del Bósforo",
            "Té turco - Bebida nacional"
        ]
        
        return destination
    }
    
    private func createReykjavikDestination() -> Destination {
        var destination = Destination(
            name: "Reykjavik",
            country: "Islandia",
            description: "Capital nórdica perfecta para ver auroras boreales y paisajes únicos.",
            climate: .cold,
            budget: .luxury,
            rating: 4.6,
            popularActivities: ["Auroras Boreales", "Géiseres", "Blue Lagoon", "Glaciares"],
            bestTimeToVisit: "Sep - Marzo (Auroras), Jun - Agosto (Clima)",
            isFeatured: true
        )
        
        destination.countryInfo = CountryInfo(
            capital: "Reykjavik",
            population: "368,000",
            area: "103,000 km²",
            currency: "Corona Islandesa (ISK)",
            languages: ["Islandés"],
            timeZone: "GMT (UTC+0)",
            politicalSituation: "República parlamentaria muy estable",
            safetyLevel: .safe,
            visaRequirements: "No se requiere visa para estancias cortas",
            emergencyNumber: "112"
        )
        
        destination.packingSuggestions = [
            PackingSuggestion(item: "Abrigo térmico", category: "Ropa", reason: "Temperaturas bajo cero", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Guantes impermeables", category: "Ropa", reason: "Para actividades en glaciares", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Crampones", category: "Accesorios", reason: "Para caminar en hielo", isEssential: false, specificToDestination: true)
        ]
        
        destination.topAttractions = [
            "Blue Lagoon - Aguas termales geotérmicas",
            "Geysir - Géiseres naturales",
            "Gullfoss - Cascada dorada",
            "Hallgrímskirkja - Iglesia icónica",
            "Círculo Dorado - Ruta turística principal"
        ]
        
        return destination
    }
    
    private func createMarrakechDestination() -> Destination {
        var destination = Destination(
            name: "Marrakech",
            country: "Marruecos",
            description: "Ciudad imperial llena de colores, sabores y tradiciones milenarias.",
            climate: .arid,
            budget: .budget,
            rating: 4.4,
            popularActivities: ["Medina", "Palacios", "Jardines", "Hammam"],
            bestTimeToVisit: "Oct - Abril"
        )
        
        destination.packingSuggestions = [
            PackingSuggestion(item: "Botella de agua", category: "Esenciales", reason: "Hidratación en clima seco", isEssential: true, specificToDestination: true),
            PackingSuggestion(item: "Pañuelo", category: "Accesorios", reason: "Protección contra polvo y arena", isEssential: false, specificToDestination: true)
        ]
        
        destination.topAttractions = [
            "Plaza Jemaa el-Fna - Corazón de la medina",
            "Palacio Bahía - Arquitectura marroquí",
            "Jardines Majorelle - Oasis azul",
            "Mezquita Koutoubia - Minarete icónico",
            "Tumbas Saadíes - Sitio histórico"
        ]
        
        return destination
    }
    
    private func createRomeDestination() -> Destination {
        var destination = Destination(
            name: "Roma",
            country: "Italia",
            description: "La Ciudad Eterna con historia, arte y gastronomía incomparables.",
            climate: .mediterranean,
            budget: .moderate,
            rating: 4.7,
            popularActivities: ["Coliseo", "Vaticano", "Gastronomía", "Historia"],
            bestTimeToVisit: "Abril - Junio, Sep - Oct"
        )
        
        destination.topAttractions = [
            "Coliseo - Anfiteatro romano",
            "Vaticano - Ciudad Estado independiente",
            "Fontana de Trevi - Fuente barroca",
            "Panteón - Templo romano",
            "Foro Romano - Ruinas del imperio"
        ]
        
        destination.foodRecommendations = [
            "Pizza al taglio - Pizza romana",
            "Carbonara - Pasta con huevo y panceta",
            "Gelato - Helado italiano",
            "Supplì - Bolas de arroz fritas"
        ]
        
        return destination
    }
}
