//
//  Trip.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import Foundation

enum TripType: String, CaseIterable, Codable {
    case business = "Negocios"
    case vacation = "Vacaciones"
    case adventure = "Aventura"
    case family = "Familia"
    case romantic = "Romántico"
    case backpacking = "Mochilero"
    
    var icon: String {
        switch self {
        case .business: return "briefcase.fill"
        case .vacation: return "sun.max.fill"
        case .adventure: return "mountain.2.fill"
        case .family: return "figure.2.and.child.holdinghands"
        case .romantic: return "heart.fill"
        case .backpacking: return "backpack.fill"
        }
    }
}

struct Trip: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var type: TripType
    var checklist: [ChecklistItem]
    var events: [TripEvent] = []
    var imageURL: String?
    var notes: String = ""
    var isCompleted: Bool = false
    
    // Computed properties
    var daysRemaining: Int {
        let calendar = Calendar.current
        // Use startOfDay to properly compare dates
        let today = calendar.startOfDay(for: Date())
        let tripStart = calendar.startOfDay(for: startDate)
        
        if tripStart > today {
            // Calculate days and round up (if trip is tomorrow, show 1 day)
            let components = calendar.dateComponents([.day], from: today, to: tripStart)
            return max(1, components.day ?? 0)  // Minimum 1 day if in future
        }
        return 0
    }
    
    var duration: Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }
    
    var checklistProgress: Double {
        guard !checklist.isEmpty else { return 0.0 }
        let completedItems = checklist.filter { $0.isCompleted }.count
        return Double(completedItems) / Double(checklist.count)
    }
    
    var isUpcoming: Bool {
        return startDate > Date()
    }
    
    var isActive: Bool {
        let now = Date()
        return startDate <= now && endDate >= now
    }
    
    var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "es_ES")
        
        let startString = formatter.string(from: startDate)
        let endString = formatter.string(from: endDate)
        
        return "\(startString) - \(endString)"
    }
    
    init(name: String, destination: String, startDate: Date, endDate: Date, type: TripType, imageURL: String? = nil) {
        self.name = name
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.type = type
        self.imageURL = imageURL
        self.checklist = Self.generateDefaultChecklist(for: type)
    }
    
    private static func generateDefaultChecklist(for type: TripType) -> [ChecklistItem] {
        var items: [ChecklistItem] = []
        
        // Items esenciales para todos los viajes
        items.append(contentsOf: [
            ChecklistItem(name: "Pasaporte", category: .documents, isEssential: true),
            ChecklistItem(name: "Tarjeta de embarque", category: .documents, isEssential: true),
            ChecklistItem(name: "Cargador del móvil", category: .electronics, isEssential: true),
            ChecklistItem(name: "Cepillo de dientes", category: .toiletries, isEssential: true),
            ChecklistItem(name: "Medicamentos personales", category: .medications, isEssential: true)
        ])
        
        // Items específicos por tipo de viaje
        switch type {
        case .business:
            items.append(contentsOf: [
                ChecklistItem(name: "Trajes", category: .clothing),
                ChecklistItem(name: "Corbatas", category: .accessories),
                ChecklistItem(name: "Portátil", category: .electronics),
                ChecklistItem(name: "Documentos de trabajo", category: .documents)
            ])
        case .vacation, .family:
            items.append(contentsOf: [
                ChecklistItem(name: "Bañador", category: .clothing),
                ChecklistItem(name: "Protector solar", category: .toiletries),
                ChecklistItem(name: "Cámara", category: .electronics),
                ChecklistItem(name: "Gafas de sol", category: .accessories)
            ])
        case .adventure, .backpacking:
            items.append(contentsOf: [
                ChecklistItem(name: "Botas de montaña", category: .clothing),
                ChecklistItem(name: "Mochila", category: .accessories),
                ChecklistItem(name: "Saco de dormir", category: .other),
                ChecklistItem(name: "Kit de primeros auxilios", category: .medications)
            ])
        case .romantic:
            items.append(contentsOf: [
                ChecklistItem(name: "Ropa elegante", category: .clothing),
                ChecklistItem(name: "Perfume", category: .toiletries),
                ChecklistItem(name: "Cámara", category: .electronics)
            ])
        }
        
        // Items generales de ropa
        items.append(contentsOf: [
            ChecklistItem(name: "Ropa interior", category: .clothing),
            ChecklistItem(name: "Calcetines", category: .clothing),
            ChecklistItem(name: "Pijama", category: .clothing),
            ChecklistItem(name: "Chaqueta", category: .clothing)
        ])
        
        return items
    }
}