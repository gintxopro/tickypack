//
//  TripModels.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import Foundation

// MARK: - Timeline Event
struct TripEvent: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var date: Date
    var time: String?
    var icon: String
    var description: String?
    var location: String?
    var notes: String?
    var isImportant: Bool = false
    var imageURL: String?
    var participants: String?
    var isCompleted: Bool = false
    
    init(title: String, date: Date, time: String? = nil, icon: String, description: String? = nil, location: String? = nil, notes: String? = nil, isImportant: Bool = false, imageURL: String? = nil, participants: String? = nil) {
        self.title = title
        self.date = date
        self.time = time
        self.icon = icon
        self.description = description
        self.location = location
        self.notes = notes
        self.isImportant = isImportant
        self.imageURL = imageURL
        self.participants = participants
    }
}

// MARK: - Shop Item
struct ShopItem: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var price: Double
    var originalPrice: Double?
    var currency: String = "€"
    var imageURL: String?
    var imageURLs: [String] = []
    var category: ShopCategory
    var isEssential: Bool = false
    var description: String?
    var detailedDescription: String?
    var specifications: [String] = []
    var features: [String] = []
    var brand: String?
    var rating: Double = 0.0
    var reviewCount: Int = 0
    var reviews: [ProductReview] = []
    var deliveryAvailable: Bool = true
    var lockerDeliveryAvailable: Bool = true
    var deliveryDays: Int = 2
    var lockerInfo: LockerInfo?
    var inStock: Bool = true
    var stockCount: Int?
    
    init(name: String, price: Double, category: ShopCategory, imageURL: String? = nil, isEssential: Bool = false, description: String? = nil) {
        self.name = name
        self.price = price
        self.category = category
        self.imageURL = imageURL
        self.isEssential = isEssential
        self.description = description
        if let imageURL = imageURL {
            self.imageURLs = [imageURL]
        }
    }
    
    var formattedPrice: String {
        return String(format: "%.2f%@", price, currency)
    }
    
    var formattedOriginalPrice: String? {
        guard let originalPrice = originalPrice else { return nil }
        return String(format: "%.2f%@", originalPrice, currency)
    }
    
    var discountPercentage: Int? {
        guard let originalPrice = originalPrice, originalPrice > price else { return nil }
        return Int(((originalPrice - price) / originalPrice) * 100)
    }
    
    var averageRating: String {
        return String(format: "%.1f", rating)
    }
}

// MARK: - Product Review
struct ProductReview: Identifiable, Codable, Hashable {
    let id = UUID()
    var userName: String
    var rating: Int
    var title: String
    var comment: String
    var date: Date
    var verified: Bool = false
    var helpful: Int = 0
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
}

// MARK: - Locker Info
struct LockerInfo: Codable, Hashable {
    var city: String
    var address: String
    var lockerCode: String
    var estimatedDeliveryDate: Date?
    var openingHours: String
    var instructions: String?
}

enum ShopCategory: String, CaseIterable, Identifiable, Codable {
    case clothing = "Ropa"
    case electronics = "Electrónicos"
    case toiletries = "Aseo Personal"
    case accessories = "Accesorios"
    case travel = "Viaje"
    case health = "Salud"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .clothing: return "tshirt.fill"
        case .electronics: return "iphone"
        case .toiletries: return "paintbrush.fill"
        case .accessories: return "bag.fill"
        case .travel: return "suitcase.fill"
        case .health: return "pills.fill"
        }
    }
}

// MARK: - Document
struct TripDocument: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var type: DocumentType
    var dateCreated: Date
    var filePath: String
    var notes: String?
    
    init(name: String, type: DocumentType, filePath: String, notes: String? = nil) {
        self.name = name
        self.type = type
        self.filePath = filePath
        self.dateCreated = Date()
        self.notes = notes
    }
}

enum DocumentType: String, CaseIterable, Identifiable, Codable {
    case passport = "Pasaporte"
    case visa = "Visa"
    case ticket = "Billete"
    case insurance = "Seguro"
    case booking = "Reserva"
    case vaccination = "Vacunas"
    case other = "Otros"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .passport: return "book.closed.fill"
        case .visa: return "doc.text.fill"
        case .ticket: return "ticket.fill"
        case .insurance: return "shield.fill"
        case .booking: return "building.2.fill"
        case .vaccination: return "cross.fill"
        case .other: return "doc.fill"
        }
    }
}