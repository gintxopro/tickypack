//
//  TripDashboardEmbeddedView.swift
//  tickypack
//
//  Created by OnePack on 26/10/25.
//

import SwiftUI

/// Embeddable version of TripDashboard content for use in expanded card
struct TripDashboardEmbeddedView: View {
    let trip: Trip
    @State private var selectedSegment: TripDashboardSegment = .checkList
    @StateObject private var dataStore = DataStore.shared
    
    // Color temático basado en el tipo de viaje
    private var themeColor: Color {
        switch trip.type.rawValue.lowercased() {
        case let type where type.contains("vacaciones") || type.contains("vacation"):
            return .orange
        case let type where type.contains("romántico") || type.contains("romantic"):
            return .red
        case let type where type.contains("negocios") || type.contains("business") || type.contains("conferencia"):
            return .blue
        case let type where type.contains("familia") || type.contains("family"):
            return .green
        case let type where type.contains("aventura") || type.contains("adventure"):
            return .purple
        case let type where type.contains("relajación") || type.contains("relax"):
            return .mint
        case let type where type.contains("cultural") || type.contains("cultura"):
            return .brown
        default:
            return .accentColor
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Trip info header (fechas, destino, días restantes)
            tripInfoHeader
            
            // Custom Segmented Control
            segmentedControl
            
            // Content for selected segment
            switch selectedSegment {
            case .checkList:
                ChecklistContentView(trip: trip)
            case .timeline:
                TimelineView(trip: trip)
            case .shop:
                ShopView(trip: trip)
            case .docs:
                DocumentosView(trip: trip)
            case .tips:
                TipsView(trip: trip)
            }
        }
    }
    
    private var segmentedControl: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(TripDashboardSegment.allCases) { segment in
                    segmentButton(for: segment)
                }
            }
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            Divider()
        }
    }
    
    private func segmentButton(for segment: TripDashboardSegment) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedSegment = segment
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: segment.icon)
                    .font(.caption)
                Text(segment.title)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundColor(selectedSegment == segment ? .white : .primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                selectedSegment == segment ? themeColor : Color.clear
            )
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Trip Info Header
    private var tripInfoHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Título con ícono a la izquierda
            HStack(spacing: 8) {
                Image(systemName: trip.type.icon)
                    .foregroundColor(themeColor)
                    .font(.title2)
                
                Text(trip.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            
            // Fechas + Días restantes en la misma línea
            HStack(spacing: 8) {
                Text(trip.formattedDateRange)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                // Días restantes en badge/cápsula
                if trip.daysRemaining > 0 {
                    Text("Faltan \(trip.daysRemaining) días")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.orange)
                        .cornerRadius(10)
                } else if trip.daysRemaining == 0 {
                    Text("Hoy")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.green)
                        .cornerRadius(10)
                } else {
                    Text("En curso")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                
                Spacer()
            }
            
            // Destino con icono de localización debajo
            HStack(spacing: 4) {
                Image(systemName: "location.fill")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(trip.destination)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    TripDashboardEmbeddedView(trip: sampleTrip)
}
