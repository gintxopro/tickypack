//
//  AddTripView.swift
//  tickypack
//
//  Created by OnePack on 16/10/25.
//

import SwiftUI

struct AddTripView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataStore = DataStore.shared
    private let bookingService = TravelBookingService.shared
    
    @State private var tripName = ""
    @State private var destination = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(86400 * 7) // 7 days later
    @State private var notes = ""
    @State private var selectedTripType: TripType = .vacation
    
    // Estados para los modales de búsqueda
    @State private var showingTransportOptions = false
    @State private var showingAccommodationOptions = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Información del Viaje") {
                    TextField("Nombre del viaje", text: $tripName)
                    TextField("Destino", text: $destination)
                }
                
                Section("Fechas") {
                    DatePicker("Fecha de inicio", selection: $startDate, displayedComponents: .date)
                    DatePicker("Fecha de fin", selection: $endDate, displayedComponents: .date)
                }
                
                Section("Tipo de Viaje") {
                    Picker("Tipo", selection: $selectedTripType) {
                        ForEach(TripType.allCases, id: \.self) { tripType in
                            Label(tripType.rawValue, systemImage: tripType.icon)
                                .tag(tripType)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                // Nueva sección de búsqueda - VERSIÓN DE PRUEBA SIEMPRE VISIBLE
                // if !destination.isEmpty {
                    Section("✈️ Planifica tu viaje") {
                        // Botón de transporte
                        Button {
                            showingTransportOptions = true
                        } label: {
                            HStack {
                                Image(systemName: "airplane.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.title2)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("¿Ya tienes cómo ir?")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text("Busca vuelos, trenes y más")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // Botón de alojamiento
                        Button {
                            showingAccommodationOptions = true
                        } label: {
                            HStack {
                                Image(systemName: "bed.double.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.title2)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("¿Ya tienes dónde alojarte?")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text("Encuentra hoteles, apartamentos y más")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                // }
                
                Section("Notas") {
                    TextField("Notas adicionales (opcional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Nuevo Viaje")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveTrip()
                    }
                    .disabled(tripName.isEmpty || destination.isEmpty)
                }
            }
            .sheet(isPresented: $showingTransportOptions) {
                TransportSearchModal(
                    destination: destination,
                    startDate: startDate,
                    endDate: endDate
                )
            }
            .sheet(isPresented: $showingAccommodationOptions) {
                AccommodationSearchModal(
                    destination: destination,
                    startDate: startDate,
                    endDate: endDate
                )
            }
        }
    }
    
    private func saveTrip() {
        let newTrip = Trip(
            name: tripName,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            type: selectedTripType
        )
        
        // Add notes if provided
        var tripWithNotes = newTrip
        if !notes.isEmpty {
            tripWithNotes.notes = notes
        }
        
        dataStore.addTrip(tripWithNotes)
        dismiss()
    }
}

// MARK: - Modal de Búsqueda de Transporte
struct TransportSearchModal: View {
    let destination: String
    let startDate: Date
    let endDate: Date
    @Environment(\.dismiss) private var dismiss
    private let bookingService = TravelBookingService.shared
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Text("Encuentra la mejor manera de llegar a \(destination)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 8)
                } header: {
                    HStack {
                        Image(systemName: "airplane")
                        Text("Opciones de Transporte")
                    }
                    .font(.headline)
                }
                
                ForEach(bookingService.transportPlatforms) { platform in
                    Button {
                        openTransportSearch(platform: platform)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: platform.icon)
                                .foregroundColor(.blue)
                                .font(.title2)
                                .frame(width: 30)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(platform.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    if platform.isPartner {
                                        Text("PARTNER")
                                            .font(.caption2)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.blue)
                                            .cornerRadius(4)
                                    }
                                }
                                
                                Text(platform.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "arrow.up.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Transporte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func openTransportSearch(platform: BookingPlatform) {
        if let url = bookingService.buildTransportationURL(
            platform: platform,
            destination: destination,
            startDate: startDate,
            endDate: endDate
        ) {
            bookingService.openURL(url)
            dismiss()
        }
    }
}

// MARK: - Modal de Búsqueda de Alojamiento
struct AccommodationSearchModal: View {
    let destination: String
    let startDate: Date
    let endDate: Date
    @Environment(\.dismiss) private var dismiss
    private let bookingService = TravelBookingService.shared
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Text("Descubre las mejores opciones de alojamiento en \(destination)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 8)
                } header: {
                    HStack {
                        Image(systemName: "bed.double")
                        Text("Opciones de Alojamiento")
                    }
                    .font(.headline)
                }
                
                ForEach(bookingService.accommodationPlatforms) { platform in
                    Button {
                        openAccommodationSearch(platform: platform)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: platform.icon)
                                .foregroundColor(.green)
                                .font(.title2)
                                .frame(width: 30)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(platform.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    if platform.isPartner {
                                        Text("PARTNER")
                                            .font(.caption2)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.green)
                                            .cornerRadius(4)
                                    }
                                }
                                
                                Text(platform.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "arrow.up.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Alojamiento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func openAccommodationSearch(platform: BookingPlatform) {
        if let url = bookingService.buildAccommodationURL(
            platform: platform,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            guests: 2
        ) {
            bookingService.openURL(url)
            dismiss()
        }
    }
}

#Preview {
    AddTripView()
}
