//
//  EventDetailView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct EventDetailView: View {
    let event: TripEvent
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataStore = DataStore.shared
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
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
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "es_ES")
        return formatter
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header con icono y título
                    headerSection
                    
                    // Información básica
                    basicInfoSection
                    
                    // Detalles y descripción
                    if event.description != nil || event.notes != nil {
                        detailsSection
                    }
                    
                    // Participantes
                    if let participants = event.participants {
                        participantsSection(participants)
                    }
                    
                    // Imagen (preparado para futuras implementaciones)
                    if let imageURL = event.imageURL {
                        imageSection(imageURL)
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("Detalles del Evento")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showingEditSheet = true
                        } label: {
                            Label("Editar", systemImage: "pencil")
                        }
                        
                        Button {
                            dataStore.toggleEventCompletion(event, in: trip)
                        } label: {
                            Label(event.isCompleted ? "Marcar incompleto" : "Marcar completado", 
                                  systemImage: event.isCompleted ? "circle" : "checkmark.circle")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(themeColor)
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditEventView(event: event, trip: trip)
        }
        .alert("Eliminar Evento", isPresented: $showingDeleteAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                dataStore.deleteEvent(event, from: trip)
                dismiss()
            }
        } message: {
            Text("¿Estás seguro de que quieres eliminar este evento? Esta acción no se puede deshacer.")
        }
    }
    
    // MARK: - Secciones de la vista
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: event.icon)
                    .font(.title2)
                    .foregroundColor(themeColor)
                    .frame(width: 40, height: 40)
                    .background(themeColor.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(event.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        if event.isImportant {
                            Image(systemName: "star.fill")
                                .foregroundColor(.orange)
                        }
                    }
                    
                    HStack {
                        Image(systemName: event.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(event.isCompleted ? .green : .gray)
                        Text(event.isCompleted ? "Completado" : "Pendiente")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Información Básica")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 12) {
                // Fecha
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(themeColor)
                        .frame(width: 20)
                    Text("Fecha")
                        .fontWeight(.medium)
                    Spacer()
                    Text(dateFormatter.string(from: event.date))
                        .foregroundColor(.secondary)
                }
                
                // Hora
                if let time = event.time {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(themeColor)
                            .frame(width: 20)
                        Text("Hora")
                            .fontWeight(.medium)
                        Spacer()
                        Text(time)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Ubicación
                if let location = event.location {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(themeColor)
                            .frame(width: 20)
                        Text("Ubicación")
                            .fontWeight(.medium)
                        Spacer()
                        Text(location)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Detalles")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 12) {
                // Descripción
                if let description = event.description {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "text.alignleft")
                                .foregroundColor(themeColor)
                                .frame(width: 20)
                            Text("Descripción")
                                .fontWeight(.medium)
                        }
                        Text(description)
                            .foregroundColor(.secondary)
                            .padding(.leading, 28)
                    }
                }
                
                // Notas
                if let notes = event.notes {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "note.text")
                                .foregroundColor(themeColor)
                                .frame(width: 20)
                            Text("Notas")
                                .fontWeight(.medium)
                        }
                        Text(notes)
                            .foregroundColor(.secondary)
                            .padding(.leading, 28)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private func participantsSection(_ participants: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Participantes")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack {
                Image(systemName: "person.2.fill")
                    .foregroundColor(themeColor)
                    .frame(width: 20)
                Text(participants)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private func imageSection(_ imageURL: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Imagen")
                .font(.headline)
                .foregroundColor(.primary)
            
            // Placeholder para imagen futura
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray5))
                .frame(height: 200)
                .overlay(
                    VStack {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Imagen del evento")
                            .foregroundColor(.secondary)
                    }
                )
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    let sampleEvent = TripEvent(
        title: "Visita Sagrada Familia",
        date: Date(),
        time: "10:00",
        icon: "building.columns.fill",
        description: "Tour guiado por la basílica de la Sagrada Familia. Una experiencia única para conocer la obra maestra de Gaudí.",
        location: "Sagrada Família, Barcelona",
        notes: "Recordar llevar cámara y llegar 15 minutos antes. Comprar entradas online para evitar colas.",
        isImportant: true,
        participants: "María, Juan, Pedro"
    )
    EventDetailView(event: sampleEvent, trip: sampleTrip)
}