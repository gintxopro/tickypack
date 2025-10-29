//
//  WalletStyleCardsView.swift
//  tickypack
//
//  Comportamiento tipo Apple Wallet - Ampliación in-place
//

import SwiftUI

struct WalletStyleCardsView: View {
    let trips: [Trip]
    @StateObject private var dataStore = DataStore.shared
    
    // Estados de interacción
    @State private var expandedTripID: UUID? = nil
    @State private var selectedCardIndex: Int = 0
    @Namespace private var animation
    
    // Ordenar: MÁS CERCANO primero (será el que está ARRIBA del stack)
    private var sortedTrips: [Trip] {
        trips.sorted { $0.startDate < $1.startDate }
    }
    
    var body: some View {
        ZStack {
            // 1. FONDO - Color azul claro
            Color(hex: "38bdf8")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 2. HEADER - Saludo y botón nuevo viaje
                headerSection
                    .padding(.top, 60)
                    .padding(.horizontal, 20)
                    .opacity(expandedTripID == nil ? 1 : 0.3)
                
                // 3. CARD STACK - Tarjetas apiladas
                if expandedTripID == nil {
                    ScrollView(showsIndicators: false) {
                        cardStackView
                            .padding(.top, 30)
                            .padding(.bottom, 120)
                    }
                } else {
                    // Stack bloqueado cuando hay tarjeta expandida
                    cardStackView
                        .padding(.top, 30)
                        .allowsHitTesting(false)
                }
                
                Spacer()
            }
            
            // 4. TARJETA EXPANDIDA (overlay, in-place)
            if let tripID = expandedTripID,
               let trip = sortedTrips.first(where: { $0.id == tripID }) {
                expandedCardView(trip: trip)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("ONEPACK")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(.white)
                Text("¡Hola Iñigo!")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
            Spacer()
            Button {
                // Acción nuevo viaje
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                    Text("Nuevo Viaje")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.2))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Card Stack View
    private var cardStackView: some View {
        ZStack(alignment: .top) {
            ForEach(sortedTrips.indices, id: \.self) { index in
                let trip = sortedTrips[index]
                let isExpanded = expandedTripID == trip.id
                
                TripCardCollapsedView(trip: trip)
                    .frame(width: 340, height: 215)
                    .offset(y: isExpanded ? 0 : CGFloat(index) * 30)
                    .scaleEffect(isExpanded ? 1.0 : 1.0)
                    .zIndex(isExpanded ? 999 : Double(sortedTrips.count - index))
                    .shadow(
                        color: .black.opacity(isExpanded ? 0.4 : 0.15),
                        radius: isExpanded ? 30 : (index == 0 ? 15 : 8),
                        y: isExpanded ? 20 : (index == 0 ? 8 : 4)
                    )
                    .opacity(expandedTripID == nil || isExpanded ? 1.0 : 0.3)
                    .offset(y: expandedTripID != nil && !isExpanded ? 10 : 0)
                    .scaleEffect(expandedTripID != nil && !isExpanded ? 0.95 : 1.0)
                    .onTapGesture {
                        handleCardTap(trip: trip)
                    }
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Expanded Card View
    private func expandedCardView(trip: Trip) -> some View {
        VStack(spacing: 0) {
            // Botón cerrar
            HStack {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        expandedTripID = nil
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 4)
                }
                .padding(.top, 60)
                .padding(.leading, 30)
                Spacer()
            }
            
            // Contenido de la tarjeta expandida
            ScrollView {
                TripDashboardEmbeddedView(trip: trip)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
            .shadow(color: .black.opacity(0.4), radius: 40, y: 20)
        }
        .transition(.scale(scale: 0.9).combined(with: .opacity))
    }
    
    // MARK: - Card Tap Handler
    private func handleCardTap(trip: Trip) {
        if expandedTripID == trip.id {
            // Cerrar si ya está expandida
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                expandedTripID = nil
            }
        } else if expandedTripID != nil {
            // Si hay otra expandida, primero cerrar y luego abrir
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                expandedTripID = nil
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandedTripID = trip.id
                }
            }
        } else {
            // Expandir directamente
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                expandedTripID = trip.id
            }
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Collapsed Card View
struct TripCardCollapsedView: View {
    let trip: Trip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header: Título + Badge de días
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack(spacing: 4) {
                        Image(systemName: trip.type.icon)
                            .font(.system(size: 11))
                        Text(trip.type.rawValue)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(typeColor)
                }
                
                Spacer()
                
                // Badge de días
                if trip.daysRemaining >= 0 {
                    VStack(spacing: 0) {
                        Text("\(trip.daysRemaining)")
                            .font(.system(size: 20, weight: .bold))
                            .monospacedDigit()
                        Text(trip.daysRemaining == 1 ? "día" : "días")
                            .font(.system(size: 9, weight: .semibold))
                            .textCase(.uppercase)
                    }
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(trip.daysRemaining <= 3 ? Color.orange : Color.blue)
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            Divider()
                .padding(.horizontal, 16)
            
            // Destino y fechas
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("DESTINO")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    HStack(spacing: 3) {
                        Image(systemName: "location.fill")
                            .font(.caption2)
                        Text(trip.destination)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 3) {
                    Text("FECHAS")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    Text(formattedDateRange)
                        .font(.caption)
                        .fontWeight(.medium)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            
            // Checklist progress
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "checklist")
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text("Checklist")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    let completed = trip.checklist.filter { $0.isCompleted }.count
                    Text("\(completed)/\(trip.checklist.count)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }
                
                ProgressView(value: trip.checklistProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: progressColor))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)))
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .background(RoundedRectangle(cornerRadius: 20).fill(cardColor))
    }
    
    private var typeColor: Color {
        switch trip.type {
        case .vacation: return .orange
        case .romantic: return .red
        case .business: return .blue
        case .family: return .green
        case .adventure: return .purple
        case .backpacking: return .mint
        }
    }
    
    private var cardColor: Color {
        let colors: [Color] = [
            Color(red: 1.0, green: 1.0, blue: 1.0),
            Color(red: 0.98, green: 0.98, blue: 0.96),
            Color(red: 0.96, green: 0.96, blue: 0.98),
            Color(red: 0.98, green: 0.97, blue: 0.95),
        ]
        let hash = abs(trip.name.hashValue)
        return colors[hash % colors.count]
    }
    
    private var progressColor: Color {
        switch trip.checklistProgress {
        case 0..<0.3: return .red
        case 0.3..<0.7: return .orange
        default: return .green
        }
    }
    
    private var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = Locale(identifier: "es_ES")
        let start = formatter.string(from: trip.startDate)
        let end = formatter.string(from: trip.endDate)
        return "\(start) - \(end)"
    }
}
