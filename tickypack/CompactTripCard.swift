//
//  CompactTripCard.swift
//  tickypack
//
//  Created by OnePack on 23/10/25.
//

import SwiftUI

struct CompactTripCard: View {
    let trip: Trip
    let isExpanded: Bool
    var cardColor: Color = .white
    var isFrontCard: Bool = false
    var onNavigate: (() -> Void)? = nil
    var onCollapse: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // LÍNEA 1: Título del viaje + Badge de días
            HStack(alignment: .center) {
                Text(trip.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Spacer()
                
                if trip.daysRemaining >= 0 {
                    Text(daysRemainingText)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(trip.daysRemaining <= 3 ? Color.orange : Color.blue)
                        )
                        .foregroundColor(.white)
                }
            }
            .frame(height: 28)
            
            // LÍNEA 2: Tipo de viaje • Lugar • Fechas
            HStack(spacing: 6) {
                // Tipo de viaje
                HStack(spacing: 4) {
                    Image(systemName: trip.type.icon)
                        .font(.caption)
                    Text(trip.type.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .foregroundColor(iconColor)
                
                Text("•")
                    .foregroundColor(.secondary)
                
                // Lugar
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption2)
                    Text(trip.destination)
                        .font(.subheadline)
                }
                .foregroundColor(.secondary)
                
                Spacer()
                
                // Fechas (siempre una línea)
                Text(shortDateRange)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .frame(height: 22)
            
            // Contenido expandido (solo visible cuando isExpanded = true)
            if isExpanded {
                expandedContent
            }
        }
        .padding(16)
        .padding(.bottom, isExpanded ? 16 : (isFrontCard ? 16 : 100))
        .frame(minHeight: isExpanded ? nil : 90)
        .background(
            UnevenRoundedRectangle(cornerRadii: .init(
                topLeading: 20,
                bottomLeading: isExpanded ? 20 : 0,
                bottomTrailing: isExpanded ? 20 : 0,
                topTrailing: 20
            ))
            .fill(cardColor)
            .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
        )
        .gesture(
            isExpanded ? DragGesture(minimumDistance: 20)
                .onEnded { value in
                    // Si se arrastra hacia abajo, cerrar la tarjeta
                    if value.translation.height > 50 {
                        onCollapse?()
                    }
                } : nil
        )
    }
    
    @ViewBuilder
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Divider()
                .padding(.vertical, 4)
            
            // Progreso del checklist
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "checklist")
                        .foregroundColor(.blue)
                    Text("Progreso del checklist")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    let completedItems = trip.checklist.filter { $0.isCompleted }.count
                    Text("\(completedItems)/\(trip.checklist.count)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }
                
                ProgressView(value: trip.checklistProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: progressColor))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                
                Text("\(Int(trip.checklistProgress * 100))% completado")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
            
            // Información del clima (placeholder)
            HStack(spacing: 12) {
                Image(systemName: "cloud.sun.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Clima en \(trip.destination)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("21°C - Soleado")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
            
            // Botón para ver detalles completos
            Button {
                onNavigate?()
            } label: {
                HStack {
                    Image(systemName: "arrow.right.circle.fill")
                    Text("Ver todos los detalles")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.91, green: 0.2, blue: 0.55), Color(red: 1.0, green: 0.6, blue: 0.2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
    }
    
    private var iconColor: Color {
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
    
    private var progressColor: Color {
        switch trip.checklistProgress {
        case 0..<0.3:
            return .red
        case 0.3..<0.7:
            return .orange
        default:
            return .green
        }
    }
    
    private var daysRemainingText: String {
        let days = trip.daysRemaining
        
        if days < 0 { return "En curso" }
        if days == 0 { return "Hoy" }
        if days == 1 { return "Falta 1 día" }
        return "Faltan \(days) días"
    }
    
    private var shortDateRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = Locale(identifier: "es_ES")
        
        let startString = formatter.string(from: trip.startDate)
        let endString = formatter.string(from: trip.endDate)
        
        return "\(startString) - \(endString)"
    }
}

#Preview {
    VStack(spacing: 20) {
        CompactTripCard(
            trip: Trip(
                name: "Fin de semana en Barcelona",
                destination: "Barcelona",
                startDate: Calendar.current.date(byAdding: .day, value: 5, to: Date())!,
                endDate: Calendar.current.date(byAdding: .day, value: 7, to: Date())!,
                type: .vacation
            ),
            isExpanded: false
        )
        
        CompactTripCard(
            trip: Trip(
                name: "Conferencia Tecnológica",
                destination: "San Francisco",
                startDate: Calendar.current.date(byAdding: .day, value: 15, to: Date())!,
                endDate: Calendar.current.date(byAdding: .day, value: 18, to: Date())!,
                type: .business
            ),
            isExpanded: true
        )
    }
    .padding()
}
