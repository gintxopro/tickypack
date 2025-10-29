//
//  TripCard.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//

import SwiftUI

struct TripCard: View {
    let trip: Trip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header with type icon and days remaining
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: trip.type.icon)
                        .foregroundColor(iconColor)
                    Text(trip.type.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(iconColor)
                }
                
                Spacer()
                
                if trip.daysRemaining > 0 {
                    Text(daysRemainingText)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.15))
                        .foregroundColor(.orange)
                        .cornerRadius(8)
                }
            }
            
            // Trip name
            Text(trip.name)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            // Location and date in same line
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(trip.destination)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(trip.formattedDateRange)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Checklist progress - compact
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Checklist")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    let completedItems = trip.checklist.filter { $0.isCompleted }.count
                    Text("\(completedItems) de \(trip.checklist.count) items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(Int(trip.checklistProgress * 100))% completado")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                ProgressView(value: trip.checklistProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: progressColor))
                    .scaleEffect(x: 1, y: 1.2, anchor: .center)
            }
        }
        .padding(14)
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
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
        
        if days < 0 {
            let passed = abs(days)
            if passed == 0 { return "Hoy" }
            if passed == 1 { return "Comenzó hace 1 día" }
            return "Comenzó hace \(passed) días"
        }
        if days == 0 { return "Hoy" }
        if days == 1 { return "Falta 1 día" }
        return "Faltan \(days) días"
    }
}
