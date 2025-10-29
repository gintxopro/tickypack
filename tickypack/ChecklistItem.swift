//
//  ChecklistItem.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import Foundation

enum ChecklistCategory: String, CaseIterable, Identifiable, Codable {
    case documents = "Documentos"
    case clothing = "Ropa"
    case electronics = "Electrónicos"
    case toiletries = "Aseo Personal"
    case medications = "Medicamentos"
    case entertainment = "Entretenimiento"
    case accessories = "Accesorios"
    case other = "Otros"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .documents: return "doc.text.fill"
        case .clothing: return "tshirt.fill"
        case .electronics: return "iphone"
        case .toiletries: return "paintbrush.fill"
        case .medications: return "pills.fill"
        case .entertainment: return "book.fill"
        case .accessories: return "bag.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .documents: return "orange"
        case .clothing: return "blue"
        case .electronics: return "purple"
        case .toiletries: return "green"
        case .medications: return "red"
        case .entertainment: return "pink"
        case .accessories: return "brown"
        case .other: return "gray"
        }
    }
}

struct ChecklistItem: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var category: ChecklistCategory
    var isCompleted: Bool = false
    var isEssential: Bool = false
    var notes: String = ""
    var subItems: [ChecklistSubItem] = []
    
    /// Indicates if this item can be added to Apple Wallet
    var canAddToWallet: Bool {
        // Check if it's a documents category item that can go to Wallet
        guard category == .documents else { return false }
        
        let walletCompatibleItems = [
            // Boarding passes
            "tarjeta de embarque", "boarding pass", "tarjeta embarque", "pase de abordar",
            "billete de avión", "billete avión", "ticket avión", "boleto de avión", "boleto avión",
            
            // Travel tickets
            "billete de tren", "billete tren", "ticket tren", "boleto tren",
            "billete de autobús", "billete autobús", "ticket autobús", "boleto autobús",
            "billete de metro", "billete metro", "ticket metro",
            
            // Event tickets
            "entrada", "ticket", "boleto", "billete evento", "entrada evento",
            "entrada concierto", "entrada espectáculo", "entrada museo",
            
            // Hotel and accommodation
            "confirmación hotel", "reserva hotel", "voucher hotel",
            "confirmación alojamiento", "reserva alojamiento",
            
            // Rental confirmations
            "confirmación coche", "reserva coche", "alquiler coche", "rental car",
            
            // Insurance
            "seguro de viaje", "seguro viaje", "póliza seguro",
            
            // Loyalty cards
            "tarjeta de fidelidad", "tarjeta fidelidad", "tarjeta cliente",
            
            // Digital documents that might have QR/barcodes
            "código qr", "qr", "código de barras", "barcode"
        ]
        
        let itemNameLower = name.lowercased()
        return walletCompatibleItems.contains { itemNameLower.contains($0) }
    }
    
    init(name: String, category: ChecklistCategory, isEssential: Bool = false, notes: String = "") {
        self.name = name
        self.category = category
        self.isEssential = isEssential
        self.notes = notes
    }
    
    var hasSubItems: Bool {
        !subItems.isEmpty
    }
    
    var subItemsProgress: Double {
        guard !subItems.isEmpty else { return 0 }
        let completed = subItems.filter { $0.isCompleted }.count
        return Double(completed) / Double(subItems.count)
    }
}

struct ChecklistSubItem: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var isCompleted: Bool = false
    var notes: String = ""
    
    init(name: String, notes: String = "") {
        self.name = name
        self.notes = notes
    }
}
