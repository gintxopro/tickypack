//
//  TripDashboardSegment.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import Foundation

enum TripDashboardSegment: String, CaseIterable, Identifiable {
    case checkList = "CHECK-LIST"
    case timeline = "TIMELINE"  
    case shop = "SHOP"
    case docs = "DOCS"
    case tips = "TIPS"
    
    var id: String { self.rawValue }
    
    var title: String {
        switch self {
        case .checkList: return "CHECK-LIST"
        case .timeline: return "TIMELINE"
        case .shop: return "SHOP"
        case .docs: return "DOCS"
        case .tips: return "TIPS"
        }
    }
    
    var icon: String {
        switch self {
        case .checkList: return "checkmark.circle.fill"
        case .timeline: return "calendar"
        case .shop: return "bag.fill"
        case .docs: return "folder.fill"
        case .tips: return "lightbulb.fill"
        }
    }
}
