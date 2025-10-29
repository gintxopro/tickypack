//
//  WallpaperManager.swift
//  tickypack
//
//  Created by LURLAB on 23/10/25.
//

import SwiftUI
import Combine

enum WallpaperType: String, CaseIterable, Codable {
    case ocean = "Océano"
    case sky = "Cielo"
    case cityNight = "Ciudad Nocturna"
    case mountains = "Montañas"
    case sunset = "Atardecer"
    case forest = "Bosque"
    case desert = "Desierto"
    case beach = "Playa"
    
    // URLs de Unsplash (imágenes de alta calidad)
    var imageURL: String {
        switch self {
        case .ocean:
            return "https://images.unsplash.com/photo-1505142468610-359e7d316be0?w=800&q=80" // Océano azul
        case .sky:
            return "https://images.unsplash.com/photo-1534088568595-a066f410bcda?w=800&q=80" // Cielo azul con nubes
        case .cityNight:
            return "https://images.unsplash.com/photo-1480714378408-67cf0d13bc1b?w=800&q=80" // Nueva York de noche
        case .mountains:
            return "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=80" // Montañas
        case .sunset:
            return "https://images.unsplash.com/photo-1495616811223-4d98c6e9c869?w=800&q=80" // Atardecer
        case .forest:
            return "https://images.unsplash.com/photo-1448375240586-882707db888b?w=800&q=80" // Bosque
        case .desert:
            return "https://images.unsplash.com/photo-1509316785289-025f5b846b35?w=800&q=80" // Desierto
        case .beach:
            return "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80" // Playa tropical
        }
    }
    
    var gradient: LinearGradient {
        switch self {
        case .ocean:
            return LinearGradient(
                colors: [
                    Color(red: 0.0, green: 0.3, blue: 0.6),
                    Color(red: 0.0, green: 0.5, blue: 0.8),
                    Color(red: 0.2, green: 0.7, blue: 0.9)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .sky:
            return LinearGradient(
                colors: [
                    Color(red: 0.4, green: 0.7, blue: 1.0),
                    Color(red: 0.6, green: 0.85, blue: 1.0),
                    Color(red: 0.8, green: 0.95, blue: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .cityNight:
            return LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.1, blue: 0.25),
                    Color(red: 0.15, green: 0.2, blue: 0.4)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mountains:
            return LinearGradient(
                colors: [
                    Color(red: 0.3, green: 0.4, blue: 0.5),
                    Color(red: 0.5, green: 0.6, blue: 0.7),
                    Color(red: 0.7, green: 0.8, blue: 0.85)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .sunset:
            return LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.4, blue: 0.2),
                    Color(red: 1.0, green: 0.6, blue: 0.3),
                    Color(red: 0.9, green: 0.7, blue: 0.5),
                    Color(red: 0.5, green: 0.5, blue: 0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .forest:
            return LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.3, blue: 0.2),
                    Color(red: 0.2, green: 0.5, blue: 0.3),
                    Color(red: 0.3, green: 0.6, blue: 0.4)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .desert:
            return LinearGradient(
                colors: [
                    Color(red: 0.9, green: 0.7, blue: 0.4),
                    Color(red: 0.95, green: 0.8, blue: 0.5),
                    Color(red: 1.0, green: 0.85, blue: 0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .beach:
            return LinearGradient(
                colors: [
                    Color(red: 0.0, green: 0.7, blue: 0.9),
                    Color(red: 0.2, green: 0.8, blue: 0.95),
                    Color(red: 0.9, green: 0.95, blue: 0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    var icon: String {
        switch self {
        case .ocean: return "water.waves"
        case .sky: return "cloud.sun.fill"
        case .cityNight: return "building.2.fill"
        case .mountains: return "mountain.2.fill"
        case .sunset: return "sunset.fill"
        case .forest: return "tree.fill"
        case .desert: return "sun.max.fill"
        case .beach: return "beach.umbrella.fill"
        }
    }
}

class WallpaperManager: ObservableObject {
    static let shared = WallpaperManager()
    
    @AppStorage("selectedWallpaper") private var wallpaperRawValue: String = WallpaperType.ocean.rawValue
    
    var selectedWallpaper: WallpaperType {
        get {
            WallpaperType(rawValue: wallpaperRawValue) ?? .ocean
        }
        set {
            wallpaperRawValue = newValue.rawValue
            objectWillChange.send()
        }
    }
    
    private init() {}
}
