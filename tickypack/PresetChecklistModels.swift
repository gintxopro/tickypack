//
//  PresetChecklistModels.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import Foundation
import Combine

// MARK: - Preset Checklist Models

struct PresetChecklist: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var category: PresetCategory
    var icon: String
    var items: [PresetChecklistItem]
    var tags: [String]
    var recommendedFor: [TripType]
    var estimatedPackingTime: Int // minutes
    var difficulty: PackingDifficulty
    
    init(title: String, description: String, category: PresetCategory, icon: String, items: [PresetChecklistItem], tags: [String] = [], recommendedFor: [TripType] = [], estimatedPackingTime: Int = 30, difficulty: PackingDifficulty = .easy) {
        self.title = title
        self.description = description
        self.category = category
        self.icon = icon
        self.items = items
        self.tags = tags
        self.recommendedFor = recommendedFor
        self.estimatedPackingTime = estimatedPackingTime
        self.difficulty = difficulty
    }
    
    var formattedPackingTime: String {
        if estimatedPackingTime < 60 {
            return "\(estimatedPackingTime) min"
        } else {
            let hours = estimatedPackingTime / 60
            let minutes = estimatedPackingTime % 60
            if minutes == 0 {
                return "\(hours)h"
            } else {
                return "\(hours)h \(minutes)min"
            }
        }
    }
    
    var itemCount: Int {
        return items.count
    }
    
    var essentialItemsCount: Int {
        return items.filter { $0.isEssential }.count
    }
}

struct PresetChecklistItem: Identifiable, Codable {
    let id = UUID()
    var name: String
    var category: ChecklistCategory
    var isEssential: Bool
    var notes: String
    var tips: String?
    var alternatives: [String]
    
    init(name: String, category: ChecklistCategory, isEssential: Bool = false, notes: String = "", tips: String? = nil, alternatives: [String] = []) {
        self.name = name
        self.category = category
        self.isEssential = isEssential
        self.notes = notes
        self.tips = tips
        self.alternatives = alternatives
    }
    
    // Convert to regular ChecklistItem
    func toChecklistItem() -> ChecklistItem {
        return ChecklistItem(name: name, category: category, isEssential: isEssential, notes: notes)
    }
}

enum PresetCategory: String, CaseIterable, Identifiable, Codable {
    case beach = "Playa"
    case mountain = "Montaña"
    case city = "Ciudad"
    case business = "Negocios"
    case adventure = "Aventura"
    case winter = "Invierno"
    case tropical = "Tropical"
    case camping = "Camping"
    case romantic = "Romántico"
    case family = "Familia"
    case festival = "Festivales"
    case photography = "Fotografía"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .beach: return "sun.max.fill"
        case .mountain: return "mountain.2.fill"
        case .city: return "building.2.fill"
        case .business: return "briefcase.fill"
        case .adventure: return "figure.hiking"
        case .winter: return "snowflake"
        case .tropical: return "leaf.fill"
        case .camping: return "tent.fill"
        case .romantic: return "heart.fill"
        case .family: return "figure.2.and.child.holdinghands"
        case .festival: return "music.note"
        case .photography: return "camera.fill"
        }
    }
    
    var color: String {
        switch self {
        case .beach: return "orange"
        case .mountain: return "green"
        case .city: return "blue"
        case .business: return "gray"
        case .adventure: return "red"
        case .winter: return "cyan"
        case .tropical: return "mint"
        case .camping: return "brown"
        case .romantic: return "pink"
        case .family: return "yellow"
        case .festival: return "purple"
        case .photography: return "indigo"
        }
    }
}

enum PackingDifficulty: String, CaseIterable, Codable {
    case easy = "Fácil"
    case moderate = "Moderado"
    case advanced = "Avanzado"
    
    var icon: String {
        switch self {
        case .easy: return "1.circle.fill"
        case .moderate: return "2.circle.fill"
        case .advanced: return "3.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .easy: return "green"
        case .moderate: return "orange"
        case .advanced: return "red"
        }
    }
}

// MARK: - Preset Checklist Provider

class PresetChecklistProvider: ObservableObject {
    static let shared = PresetChecklistProvider()
    
    private init() {}
    
    lazy var presetLists: [PresetChecklist] = {
        return [
            // PLAYA
            PresetChecklist(
                title: "Vacaciones de Playa",
                description: "Todo lo necesario para unas perfectas vacaciones junto al mar",
                category: .beach,
                icon: "sun.max.fill",
                items: [
                    PresetChecklistItem(name: "Tarjeta de embarque", category: .documents, isEssential: true, notes: "Guárdala en el móvil"),
                    PresetChecklistItem(name: "Reserva del hotel", category: .documents, isEssential: true, notes: "Confirmación de booking"),
                    PresetChecklistItem(name: "Bañador", category: .clothing, isEssential: true, notes: "Lleva al menos 2 para tener recambio"),
                    PresetChecklistItem(name: "Bikini", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Protector solar SPF50+", category: .toiletries, isEssential: true, notes: "Reaplica cada 2 horas"),
                    PresetChecklistItem(name: "Gafas de sol", category: .accessories, isEssential: true, notes: "Con protección UV"),
                    PresetChecklistItem(name: "Sombrero", category: .accessories, isEssential: true),
                    PresetChecklistItem(name: "Chanclas", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Toalla de playa", category: .other, isEssential: true, notes: "Que sea de secado rápido"),
                    PresetChecklistItem(name: "Pareo", category: .clothing, notes: "Útil para cubrirse"),
                    PresetChecklistItem(name: "Crema after sun", category: .toiletries, notes: "Para cuidar la piel después del sol"),
                    PresetChecklistItem(name: "Botella de agua", category: .other, isEssential: true, notes: "Para mantenerse hidratado"),
                    PresetChecklistItem(name: "Bolsa waterproof", category: .accessories, notes: "Para proteger el móvil y objetos de valor"),
                    PresetChecklistItem(name: "Snorkel y gafas", category: .other, notes: "Si planeas hacer snorkel"),
                    PresetChecklistItem(name: "Cámara acuática", category: .electronics, notes: "Para fotos bajo el agua"),
                    PresetChecklistItem(name: "Sandalias cómodas", category: .clothing, notes: "Para caminar por la arena"),
                    PresetChecklistItem(name: "Vestido ligero", category: .clothing, notes: "Para el atardecer")
                ],
                tags: ["sol", "mar", "relax", "verano"],
                recommendedFor: [.vacation, .romantic, .family],
                estimatedPackingTime: 45,
                difficulty: .easy
            ),
            
            // MONTAÑA
            PresetChecklist(
                title: "Aventura de Montaña",
                description: "Equipo esencial para senderismo y aventuras en la montaña",
                category: .mountain,
                icon: "mountain.2.fill",
                items: [
                    PresetChecklistItem(name: "Botas de montaña", category: .clothing, isEssential: true, notes: "Impermeables y con buen agarre"),
                    PresetChecklistItem(name: "Mochila de senderismo", category: .accessories, isEssential: true, notes: "De 30-40L para rutas de día"),
                    PresetChecklistItem(name: "Chaqueta impermeable", category: .clothing, isEssential: true, notes: "Transpirable y cortavientos"),
                    PresetChecklistItem(name: "Capa base térmica", category: .clothing, isEssential: true, notes: "Para regular temperatura"),
                    PresetChecklistItem(name: "Pantalones de senderismo", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Gorro y guantes", category: .accessories, isEssential: true, notes: "Para protección en altura"),
                    PresetChecklistItem(name: "Bastones de trekking", category: .other, notes: "Reducen el impacto en rodillas"),
                    PresetChecklistItem(name: "Kit de primeros auxilios", category: .medications, isEssential: true, notes: "Básico para emergencias"),
                    PresetChecklistItem(name: "Linterna frontal", category: .electronics, isEssential: true, notes: "Con baterías de repuesto"),
                    PresetChecklistItem(name: "Brújula y mapa", category: .other, isEssential: true, notes: "No dependas solo del GPS"),
                    PresetChecklistItem(name: "Cantimplora", category: .other, isEssential: true, notes: "Mínimo 2L de capacidad"),
                    PresetChecklistItem(name: "Silbato", category: .other, isEssential: true, notes: "Para emergencias"),
                    PresetChecklistItem(name: "Protector solar", category: .toiletries, isEssential: true, notes: "El sol es más fuerte en altura"),
                    PresetChecklistItem(name: "Snacks energéticos", category: .other, isEssential: true, notes: "Frutos secos, barritas energéticas"),
                    PresetChecklistItem(name: "Calcetines técnicos", category: .clothing, isEssential: true, notes: "Evitan ampollas")
                ],
                tags: ["senderismo", "naturaleza", "aventura", "outdoor"],
                recommendedFor: [.adventure, .backpacking],
                estimatedPackingTime: 90,
                difficulty: .advanced
            ),
            
            // NEGOCIOS
            PresetChecklist(
                title: "Viaje de Negocios",
                description: "Lista profesional para reuniones y conferencias",
                category: .business,
                icon: "briefcase.fill",
                items: [
                    PresetChecklistItem(name: "Boarding pass vuelo", category: .documents, isEssential: true, notes: "Check-in online"),
                    PresetChecklistItem(name: "Entrada conferencia", category: .documents, isEssential: true, notes: "QR en Wallet"),
                    PresetChecklistItem(name: "Traje completo", category: .clothing, isEssential: true, notes: "Lleva uno de repuesto"),
                    PresetChecklistItem(name: "Camisas formales", category: .clothing, isEssential: true, notes: "Mínimo 3 para varios días"),
                    PresetChecklistItem(name: "Corbatas", category: .accessories, isEssential: true, notes: "Varias opciones"),
                    PresetChecklistItem(name: "Zapatos formales", category: .clothing, isEssential: true, notes: "Cómodos para caminar"),
                    PresetChecklistItem(name: "Portátil", category: .electronics, isEssential: true, notes: "Con cargador"),
                    PresetChecklistItem(name: "Documentos de trabajo", category: .documents, isEssential: true, notes: "En carpeta organizada"),
                    PresetChecklistItem(name: "Tarjetas de visita", category: .documents, isEssential: true, notes: "Suficientes para networking"),
                    PresetChecklistItem(name: "Adaptador universal", category: .electronics, isEssential: true),
                    PresetChecklistItem(name: "Power bank", category: .electronics, isEssential: true, notes: "Para reuniones largas"),
                    PresetChecklistItem(name: "Gemelos", category: .accessories, notes: "Para ocasiones formales"),
                    PresetChecklistItem(name: "Cinturón formal", category: .accessories, isEssential: true),
                    PresetChecklistItem(name: "Cartera ejecutiva", category: .accessories, notes: "Para documentos importantes"),
                    PresetChecklistItem(name: "Reloj formal", category: .accessories, notes: "Para completar el look profesional")
                ],
                tags: ["profesional", "reuniones", "formal", "trabajo"],
                recommendedFor: [.business],
                estimatedPackingTime: 60,
                difficulty: .moderate
            ),
            
            // CIUDAD
            PresetChecklist(
                title: "Escapada Urbana",
                description: "Lo esencial para explorar ciudades con estilo",
                category: .city,
                icon: "building.2.fill",
                items: [
                    PresetChecklistItem(name: "Ticket transporte público", category: .documents, isEssential: true, notes: "Metro, bus, tren urbano"),
                    PresetChecklistItem(name: "Entrada museo", category: .documents, notes: "Compra online y ahorra"),
                    PresetChecklistItem(name: "Zapatillas cómodas", category: .clothing, isEssential: true, notes: "Para caminar mucho"),
                    PresetChecklistItem(name: "Mochila urbana", category: .accessories, isEssential: true, notes: "Para llevar lo esencial"),
                    PresetChecklistItem(name: "Cámara", category: .electronics, isEssential: true, notes: "Para capturar momentos"),
                    PresetChecklistItem(name: "Power bank", category: .electronics, isEssential: true, notes: "Para el móvil"),
                    PresetChecklistItem(name: "Botella de agua", category: .other, isEssential: true),
                    PresetChecklistItem(name: "Ropa casual", category: .clothing, isEssential: true, notes: "Cómoda pero con estilo"),
                    PresetChecklistItem(name: "Chaqueta ligera", category: .clothing, notes: "Para cambios de temperatura"),
                    PresetChecklistItem(name: "Gafas de sol", category: .accessories, notes: "Para días soleados"),
                    PresetChecklistItem(name: "Guía de la ciudad", category: .other, notes: "O app descargada offline"),
                    PresetChecklistItem(name: "Paraguas compacto", category: .accessories, notes: "Para lluvia inesperada"),
                    PresetChecklistItem(name: "Dinero en efectivo", category: .other, isEssential: true, notes: "Para transporte público")
                ],
                tags: ["ciudad", "turismo", "cultura", "urbano"],
                recommendedFor: [.vacation, .romantic],
                estimatedPackingTime: 30,
                difficulty: .easy
            ),
            
            // CAMPING
            PresetChecklist(
                title: "Camping Perfecto",
                description: "Todo lo necesario para una aventura de camping",
                category: .camping,
                icon: "tent.fill",
                items: [
                    PresetChecklistItem(name: "Tienda de campaña", category: .other, isEssential: true, notes: "Revisa que esté completa"),
                    PresetChecklistItem(name: "Saco de dormir", category: .other, isEssential: true, notes: "Adecuado para la temperatura"),
                    PresetChecklistItem(name: "Esterilla", category: .other, isEssential: true, notes: "Para aislar del suelo"),
                    PresetChecklistItem(name: "Linterna frontal", category: .electronics, isEssential: true, notes: "Con pilas de repuesto"),
                    PresetChecklistItem(name: "Kit de cocina camping", category: .other, isEssential: true, notes: "Hornillo, utensilios básicos"),
                    PresetChecklistItem(name: "Agua potable", category: .other, isEssential: true, notes: "Suficiente para toda la estancia"),
                    PresetChecklistItem(name: "Kit de primeros auxilios", category: .medications, isEssential: true),
                    PresetChecklistItem(name: "Repelente de insectos", category: .toiletries, isEssential: true),
                    PresetChecklistItem(name: "Protector solar", category: .toiletries, isEssential: true),
                    PresetChecklistItem(name: "Ropa de abrigo", category: .clothing, isEssential: true, notes: "Las noches pueden ser frías"),
                    PresetChecklistItem(name: "Papel higiénico", category: .toiletries, isEssential: true),
                    PresetChecklistItem(name: "Bolsas de basura", category: .other, isEssential: true, notes: "Leave no trace"),
                    PresetChecklistItem(name: "Cuerda/Paracord", category: .other, notes: "Útil para múltiples usos"),
                    PresetChecklistItem(name: "Multiherramienta", category: .other, notes: "Navaja suiza o similar")
                ],
                tags: ["camping", "naturaleza", "outdoor", "aventura"],
                recommendedFor: [.adventure, .backpacking, .family],
                estimatedPackingTime: 120,
                difficulty: .advanced
            ),
            
            // INVIERNO
            PresetChecklist(
                title: "Destino de Invierno",
                description: "Lista especializada para viajes a destinos fríos",
                category: .winter,
                icon: "snowflake",
                items: [
                    PresetChecklistItem(name: "Abrigo térmico", category: .clothing, isEssential: true, notes: "Impermeable y cortavientos"),
                    PresetChecklistItem(name: "Botas de invierno", category: .clothing, isEssential: true, notes: "Antideslizantes"),
                    PresetChecklistItem(name: "Guantes impermeables", category: .accessories, isEssential: true),
                    PresetChecklistItem(name: "Gorro de lana", category: .accessories, isEssential: true),
                    PresetChecklistItem(name: "Bufanda", category: .accessories, isEssential: true),
                    PresetChecklistItem(name: "Ropa interior térmica", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Calcetines de lana", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Pantalones térmicos", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Crema hidratante", category: .toiletries, isEssential: true, notes: "El frío reseca la piel"),
                    PresetChecklistItem(name: "Bálsamo labial", category: .toiletries, isEssential: true),
                    PresetChecklistItem(name: "Gafas de sol", category: .accessories, notes: "Para la nieve"),
                    PresetChecklistItem(name: "Hand warmers", category: .other, notes: "Para calentar las manos")
                ],
                tags: ["frío", "nieve", "invierno", "térmico"],
                recommendedFor: [.vacation, .adventure],
                estimatedPackingTime: 75,
                difficulty: .moderate
            ),
            
            // ROMÁNTICO
            PresetChecklist(
                title: "Escape Romántico",
                description: "Todo para una escapada romántica perfecta",
                category: .romantic,
                icon: "heart.fill",
                items: [
                    PresetChecklistItem(name: "Reserva restaurante", category: .documents, isEssential: true, notes: "Para cenas románticas"),
                    PresetChecklistItem(name: "Entradas espectáculo", category: .documents, notes: "Teatro, concierto, show"),
                    PresetChecklistItem(name: "Vestido elegante", category: .clothing, isEssential: true, notes: "Para cenas especiales"),
                    PresetChecklistItem(name: "Traje/Camisa formal", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Zapatos elegantes", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Perfume", category: .toiletries, isEssential: true),
                    PresetChecklistItem(name: "Ropa interior bonita", category: .clothing, isEssential: true),
                    PresetChecklistItem(name: "Cámara", category: .electronics, isEssential: true, notes: "Para capturar momentos"),
                    PresetChecklistItem(name: "Velas pequeñas", category: .other, notes: "Para crear ambiente"),
                    PresetChecklistItem(name: "Playlist romántica", category: .entertainment, notes: "Descargada offline"),
                    PresetChecklistItem(name: "Regalito sorpresa", category: .other, notes: "Algo pequeño y especial"),
                    PresetChecklistItem(name: "Champú especial", category: .toiletries, notes: "Para mimarse")
                ],
                tags: ["romántico", "cena", "elegante", "especial"],
                recommendedFor: [.romantic],
                estimatedPackingTime: 60,
                difficulty: .easy
            ),
            
            // FAMILIA
            PresetChecklist(
                title: "Viaje en Familia",
                description: "Lista completa para viajes familiares con niños",
                category: .family,
                icon: "figure.2.and.child.holdinghands",
                items: [
                    PresetChecklistItem(name: "Billetes de avión familia", category: .documents, isEssential: true, notes: "Para todos los miembros"),
                    PresetChecklistItem(name: "Entradas parque temático", category: .documents, notes: "Compra anticipada"),
                    PresetChecklistItem(name: "Botiquín familiar", category: .medications, isEssential: true, notes: "Medicamentos de todos"),
                    PresetChecklistItem(name: "Juegos y entretenimiento", category: .entertainment, isEssential: true, notes: "Para el viaje y destino"),
                    PresetChecklistItem(name: "Snacks saludables", category: .other, isEssential: true, notes: "Para todos los gustos"),
                    PresetChecklistItem(name: "Ropa de repuesto extra", category: .clothing, isEssential: true, notes: "Los niños se ensucian"),
                    PresetChecklistItem(name: "Protector solar familia", category: .toiletries, isEssential: true, notes: "Para pieles sensibles"),
                    PresetChecklistItem(name: "Bolsas para ropa sucia", category: .other, isEssential: true),
                    PresetChecklistItem(name: "Cargadores extra", category: .electronics, isEssential: true, notes: "Para tablets/móviles"),
                    PresetChecklistItem(name: "Documentación familiar", category: .documents, isEssential: true, notes: "Pasaportes, seguros"),
                    PresetChecklistItem(name: "Cámara familiar", category: .electronics, notes: "Para recuerdos"),
                    PresetChecklistItem(name: "Kit de limpieza", category: .toiletries, notes: "Toallitas, gel antibacterial")
                ],
                tags: ["familia", "niños", "seguridad", "entretenimiento"],
                recommendedFor: [.family, .vacation],
                estimatedPackingTime: 90,
                difficulty: .moderate
            )
        ]
    }()
    
    func getAllPresetLists() -> [PresetChecklist] {
        return presetLists
    }
    
    func getPresetLists(for category: PresetCategory) -> [PresetChecklist] {
        return presetLists.filter { $0.category == category }
    }
    
    func getPresetLists(for tripType: TripType) -> [PresetChecklist] {
        return presetLists.filter { $0.recommendedFor.contains(tripType) }
    }
    
    func getPresetLists(for difficulty: PackingDifficulty) -> [PresetChecklist] {
        return presetLists.filter { $0.difficulty == difficulty }
    }
    
    func searchPresetLists(query: String) -> [PresetChecklist] {
        let lowercaseQuery = query.lowercased()
        return presetLists.filter { preset in
            preset.title.lowercased().contains(lowercaseQuery) ||
            preset.description.lowercased().contains(lowercaseQuery) ||
            preset.tags.joined().lowercased().contains(lowercaseQuery)
        }
    }
}