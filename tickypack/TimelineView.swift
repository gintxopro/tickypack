//
//  TimelineView.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import SwiftUI

struct TimelineView: View {
    let trip: Trip
    @State private var showingAddEvent = false
    @ObservedObject private var dataStore = DataStore.shared
    
    private var currentTrip: Trip {
        dataStore.trips.first(where: { $0.id == trip.id }) ?? trip
    }
    
    private var events: [TripEvent] {
        currentTrip.events
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Barra de eventos (similar a Check-list)
            eventsHeader
            
            // Timeline events
            ScrollView {
                LazyVStack(spacing: 16) {
                    if events.isEmpty {
                        emptyStateView
                    } else {
                        eventsListView
                    }
                    
                    // Add event button
                    addEventButton
                }
                .padding()
            }
        }
        .sheet(isPresented: $showingAddEvent) {
            AddEventView(trip: trip)
        }
    }
    
    // Barra de eventos (similar al progressHeader del Check-list)
    private var eventsHeader: some View {
        HStack(spacing: 8) {
            Text("Eventos del Timeline")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(events.count) eventos")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.accentColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
    
    
    private var eventsListView: some View {
        LazyVStack(spacing: 12) {
            ForEach(eventsByDate.keys.sorted(), id: \.self) { date in
                if let dayEvents = eventsByDate[date] {
                    EventDaySection(date: date, events: dayEvents, trip: currentTrip)
                }
            }
        }
    }
    
    private var eventsByDate: [Date: [TripEvent]] {
        let calendar = Calendar.current
        return Dictionary(grouping: events) { event in
            calendar.startOfDay(for: event.date)
        }
    }
    
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("Sin eventos programados")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Agrega actividades, vuelos, reservas y más para organizar tu viaje")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
    }
    
    private var addEventButton: some View {
        Button {
            showingAddEvent = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Agregar Evento")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor.opacity(0.1))
            .foregroundColor(Color.accentColor)
            .cornerRadius(12)
        }
        .padding(.top)
    }
}

struct EventDaySection: View {
    let date: Date
    let events: [TripEvent]
    let trip: Trip
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(dateFormatter.string(from: date).capitalized)
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            LazyVStack(spacing: 8) {
                ForEach(events.sorted { $0.date < $1.date }) { event in
                    EventRow(event: event, trip: trip)
                }
            }
        }
    }
}

struct EventRow: View {
    let event: TripEvent
    let trip: Trip
    @ObservedObject private var dataStore = DataStore.shared
    @State private var showingEventDetail = false
    
    var body: some View {
        Button {
            showingEventDetail = true
        } label: {
            HStack(spacing: 12) {
                // Time indicator
                VStack {
                    if let time = event.time {
                        Text(time)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.accentColor)
                    }
                    
                    Image(systemName: event.icon)
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
                .frame(width: 50)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        if event.isImportant {
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                        
                        Text(event.title)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    
                    if let description = event.description {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    if let location = event.location {
                        HStack {
                            Image(systemName: "location.fill")
                                .font(.caption2)
                            Text(location)
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Completion indicator
                Button {
                    dataStore.toggleEventCompletion(event, in: trip)
                } label: {
                    Image(systemName: event.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(event.isCompleted ? .green : .gray)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .sheet(isPresented: $showingEventDetail) {
            EventDetailView(event: event, trip: trip)
        }
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    TimelineView(trip: sampleTrip)
}