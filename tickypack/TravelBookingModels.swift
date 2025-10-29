//
//  TravelBookingModels.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import Foundation
import UIKit
import Combine

// MARK: - Travel Booking Service Types

enum TransportationType: String, CaseIterable, Identifiable {
    case flights = "Vuelos"
    case trains = "Trenes"
    case buses = "Autobuses"
    case carRental = "Alquiler de coches"
    case general = "Transporte general"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .flights: return "airplane"
        case .trains: return "train.side.front.car"
        case .buses: return "bus"
        case .carRental: return "car"
        case .general: return "map"
        }
    }
}

enum AccommodationType: String, CaseIterable, Identifiable {
    case hotels = "Hoteles"
    case apartments = "Apartamentos"
    case hostels = "Hostales"
    case airbnb = "Airbnb"
    case general = "Alojamiento general"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .hotels: return "building"
        case .apartments: return "house"
        case .hostels: return "bed.double"
        case .airbnb: return "house.lodge"
        case .general: return "bed.double.circle"
        }
    }
}

// MARK: - Booking Platform Models

struct BookingPlatform: Identifiable {
    let id = UUID()
    let name: String
    let type: BookingType
    let baseURL: String
    let icon: String
    let description: String
    let isPartner: Bool // Para indicar si tenemos asociación
}

enum BookingType {
    case transportation
    case accommodation
}

// MARK: - Travel Booking Service

class TravelBookingService: ObservableObject {
    static let shared = TravelBookingService()
    
    @Published var isLoading = false
    
    private init() {}
    
    // Plataformas de transporte
    lazy var transportPlatforms: [BookingPlatform] = [
        BookingPlatform(
            name: "Skyscanner",
            type: .transportation,
            baseURL: "https://www.skyscanner.es/vuelos-de",
            icon: "airplane.circle.fill",
            description: "Busca y compara vuelos de múltiples aerolíneas",
            isPartner: false
        ),
        BookingPlatform(
            name: "Kayak",
            type: .transportation,
            baseURL: "https://www.kayak.es/flights",
            icon: "airplane.departure",
            description: "Compara precios de vuelos, hoteles y coches",
            isPartner: false
        ),
        BookingPlatform(
            name: "Renfe",
            type: .transportation,
            baseURL: "https://www.renfe.com/es/es",
            icon: "train.side.front.car",
            description: "Trenes nacionales e internacionales en España",
            isPartner: false
        ),
        BookingPlatform(
            name: "Omio",
            type: .transportation,
            baseURL: "https://www.omio.es",
            icon: "map.circle.fill",
            description: "Trenes, autobuses y vuelos en Europa",
            isPartner: false
        ),
        BookingPlatform(
            name: "Google Flights",
            type: .transportation,
            baseURL: "https://www.google.com/travel/flights",
            icon: "globe",
            description: "Búsqueda potente de vuelos de Google",
            isPartner: false
        )
    ]
    
    // Plataformas de alojamiento
    lazy var accommodationPlatforms: [BookingPlatform] = [
        BookingPlatform(
            name: "Booking.com",
            type: .accommodation,
            baseURL: "https://www.booking.com",
            icon: "building.2.crop.circle.fill",
            description: "La mayor selección de hoteles y apartamentos",
            isPartner: true
        ),
        BookingPlatform(
            name: "Airbnb",
            type: .accommodation,
            baseURL: "https://www.airbnb.es",
            icon: "house.lodge.circle.fill",
            description: "Apartamentos y experiencias únicas",
            isPartner: true
        ),
        BookingPlatform(
            name: "Hotels.com",
            type: .accommodation,
            baseURL: "https://es.hotels.com",
            icon: "bed.double.circle.fill",
            description: "Hoteles con programa de fidelización",
            isPartner: false
        ),
        BookingPlatform(
            name: "Expedia",
            type: .accommodation,
            baseURL: "https://www.expedia.es",
            icon: "suitcase.cart.fill",
            description: "Paquetes completos de viaje",
            isPartner: false
        ),
        BookingPlatform(
            name: "Hostelworld",
            type: .accommodation,
            baseURL: "https://www.hostelworld.com/es",
            icon: "person.2.circle.fill",
            description: "La mayor red de hostales del mundo",
            isPartner: false
        ),
        BookingPlatform(
            name: "Intervac",
            type: .accommodation,
            baseURL: "https://www.intervac-homeexchange.com/es",
            icon: "house.2.circle.fill",
            description: "Intercambio gratuito de casas • GRATIS",
            isPartner: true
        ),
        BookingPlatform(
            name: "Couchsurfing",
            type: .accommodation,
            baseURL: "https://www.couchsurfing.com",
            icon: "person.crop.circle.fill",
            description: "Alojamiento gratuito con locales • GRATIS",
            isPartner: true
        )
    ]
    
    func buildTransportationURL(platform: BookingPlatform, destination: String, startDate: Date, endDate: Date) -> URL? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let encodedDestination = destination.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? destination
        let startDateStr = dateFormatter.string(from: startDate)
        let endDateStr = dateFormatter.string(from: endDate)
        
        var urlString = platform.baseURL
        
        switch platform.name {
        case "Skyscanner":
            // Formato: /vuelos-de/madrid/barcelona/startdate/enddate
            urlString += "/madrid/\(encodedDestination)/\(startDateStr)/\(endDateStr)"
        case "Kayak":
            urlString += "?sort=bestflight_a&asc=true&r1=\(encodedDestination)&d1=\(startDateStr)&r2=\(encodedDestination)&d2=\(endDateStr)"
        case "Google Flights":
            urlString += "?q=flights%20to%20\(encodedDestination)%20on%20\(startDateStr)"
        default:
            urlString += "?destination=\(encodedDestination)&date=\(startDateStr)"
        }
        
        return URL(string: urlString)
    }
    
    func buildAccommodationURL(platform: BookingPlatform, destination: String, startDate: Date, endDate: Date, guests: Int = 2) -> URL? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let encodedDestination = destination.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? destination
        let startDateStr = dateFormatter.string(from: startDate)
        let endDateStr = dateFormatter.string(from: endDate)
        
        var urlString = platform.baseURL
        
        switch platform.name {
        case "Booking.com":
            urlString += "/searchresults.es.html?ss=\(encodedDestination)&checkin=\(startDateStr)&checkout=\(endDateStr)&group_adults=\(guests)"
        case "Airbnb":
            urlString += "/s/\(encodedDestination)?check_in=\(startDateStr)&check_out=\(endDateStr)&adults=\(guests)"
        case "Hotels.com":
            urlString += "/search.do?destination=\(encodedDestination)&startDate=\(startDateStr)&endDate=\(endDateStr)&rooms=1&adults=\(guests)"
        case "Expedia":
            urlString += "/Hotel-Search?destination=\(encodedDestination)&startDate=\(startDateStr)&endDate=\(endDateStr)&rooms=1&adults=\(guests)"
        case "Hostelworld":
            urlString += "/search?search_keywords=\(encodedDestination)&date_from=\(startDateStr)&date_to=\(endDateStr)"
        case "Intervac":
            urlString += "/search?location=\(encodedDestination)&start_date=\(startDateStr)&end_date=\(endDateStr)"
        case "Couchsurfing":
            urlString += "/search?location=\(encodedDestination)&start_date=\(startDateStr)&end_date=\(endDateStr)"
        default:
            urlString += "?destination=\(encodedDestination)&checkin=\(startDateStr)&checkout=\(endDateStr)"
        }
        
        return URL(string: urlString)
    }
    
    func openURL(_ url: URL) {
        DispatchQueue.main.async {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }
}