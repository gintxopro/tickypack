//
//  EditEventView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct EditEventView: View {
    let event: TripEvent
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataStore = DataStore.shared
    
    // Estados del formulario (inicializados con datos del evento)
    @State private var title: String
    @State private var selectedDate: Date
    @State private var isAllDay: Bool
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var selectedCategory: EventCategory
    @State private var location: String
    @State private var description: String
    @State private var notes: String
    @State private var isImportant: Bool
    @State private var reminderEnabled: Bool = false
    @State private var reminderTime: ReminderTime = .fifteenMinutes
    @State private var repeatEvent: RepeatOption = .never
    @State private var participants: String
    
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
    
    init(event: TripEvent, trip: Trip) {
        self.event = event
        self.trip = trip
        
        // Inicializar estados con datos del evento
        _title = State(initialValue: event.title)
        _selectedDate = State(initialValue: event.date)
        _isAllDay = State(initialValue: event.time == nil)
        _location = State(initialValue: event.location ?? "")
        _description = State(initialValue: event.description ?? "")
        _notes = State(initialValue: event.notes ?? "")
        _isImportant = State(initialValue: event.isImportant)
        _participants = State(initialValue: event.participants ?? "")
        
        // Determinar categoría basada en el icono
        let category = EventCategory.allCases.first { $0.icon == event.icon } ?? .activity
        _selectedCategory = State(initialValue: category)
        
        // Configurar horas
        if let timeString = event.time {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            if let time = formatter.date(from: timeString.components(separatedBy: " - ").first ?? timeString) {
                let calendar = Calendar.current
                let dateComponents = calendar.dateComponents([.year, .month, .day], from: event.date)
                let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
                let startDateTime = calendar.date(from: DateComponents(
                    year: dateComponents.year,
                    month: dateComponents.month,
                    day: dateComponents.day,
                    hour: timeComponents.hour,
                    minute: timeComponents.minute
                )) ?? event.date
                _startTime = State(initialValue: startDateTime)
                _endTime = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: startDateTime) ?? startDateTime)
            } else {
                _startTime = State(initialValue: event.date)
                _endTime = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: event.date) ?? event.date)
            }
        } else {
            _startTime = State(initialValue: event.date)
            _endTime = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: event.date) ?? event.date)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Sección básica
                basicSection
                
                // Sección de tiempo
                timeSection
                
                // Sección de detalles
                detailsSection
                
                // Sección de opciones avanzadas
                advancedSection
            }
            .navigationTitle("Editar Evento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        updateEvent()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(themeColor)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    // MARK: - Secciones del formulario (reutilizando de AddEventView)
    
    private var basicSection: some View {
        Section("Información Básica") {
            // Título del evento
            HStack {
                Image(systemName: "text.cursor")
                    .foregroundColor(themeColor)
                    .frame(width: 20)
                
                TextField("Título del evento", text: $title)
                    .textFieldStyle(PlainTextFieldStyle())
            }
            
            // Categoría del evento
            HStack {
                Image(systemName: selectedCategory.icon)
                    .foregroundColor(Color(selectedCategory.color))
                    .frame(width: 20)
                
                Picker("Categoría", selection: $selectedCategory) {
                    ForEach(EventCategory.allCases) { category in
                        Label(category.rawValue, systemImage: category.icon)
                            .tag(category)
                    }
                }
                .pickerStyle(MenuPickerStyle())
            }
            
            // Ubicación
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(themeColor)
                    .frame(width: 20)
                
                TextField("Ubicación (opcional)", text: $location)
                    .textFieldStyle(PlainTextFieldStyle())
            }
        }
    }
    
    private var timeSection: some View {
        Section("Fecha y Hora") {
            // Fecha
            DatePicker("Fecha", selection: $selectedDate, in: trip.startDate...trip.endDate, displayedComponents: .date)
                .datePickerStyle(CompactDatePickerStyle())
            
            // Todo el día
            Toggle("Todo el día", isOn: $isAllDay)
                .toggleStyle(SwitchToggleStyle(tint: themeColor))
            
            if !isAllDay {
                // Hora de inicio
                DatePicker("Hora de inicio", selection: $startTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(CompactDatePickerStyle())
                
                // Hora de fin
                DatePicker("Hora de fin", selection: $endTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(CompactDatePickerStyle())
            }
        }
    }
    
    private var detailsSection: some View {
        Section("Detalles") {
            // Descripción
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "text.alignleft")
                        .foregroundColor(themeColor)
                        .frame(width: 20)
                    Text("Descripción")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                TextEditor(text: $description)
                    .frame(minHeight: 60, maxHeight: 120)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            }
            .padding(.vertical, 4)
            
            // Notas adicionales
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "note.text")
                        .foregroundColor(themeColor)
                        .frame(width: 20)
                    Text("Notas")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                TextEditor(text: $notes)
                    .frame(minHeight: 60, maxHeight: 120)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            }
            .padding(.vertical, 4)
            
            // Participantes
            HStack {
                Image(systemName: "person.2.fill")
                    .foregroundColor(themeColor)
                    .frame(width: 20)
                
                TextField("Participantes (opcional)", text: $participants)
                    .textFieldStyle(PlainTextFieldStyle())
            }
        }
    }
    
    private var advancedSection: some View {
        Section("Opciones Avanzadas") {
            // Evento importante
            HStack {
                Image(systemName: isImportant ? "star.fill" : "star")
                    .foregroundColor(isImportant ? .orange : themeColor)
                    .frame(width: 20)
                
                Toggle("Marcar como importante", isOn: $isImportant)
                    .toggleStyle(SwitchToggleStyle(tint: themeColor))
            }
            
            // Recordatorio
            HStack {
                Image(systemName: reminderEnabled ? "bell.fill" : "bell")
                    .foregroundColor(reminderEnabled ? themeColor : .secondary)
                    .frame(width: 20)
                
                Toggle("Recordatorio", isOn: $reminderEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: themeColor))
            }
            
            if reminderEnabled {
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(themeColor)
                        .frame(width: 20)
                    
                    Picker("Tiempo de recordatorio", selection: $reminderTime) {
                        ForEach(ReminderTime.allCases, id: \.self) { time in
                            Text(time.displayName).tag(time)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
            }
            
            // Repetir evento
            HStack {
                Image(systemName: "repeat")
                    .foregroundColor(themeColor)
                    .frame(width: 20)
                
                Picker("Repetir", selection: $repeatEvent) {
                    ForEach(RepeatOption.allCases, id: \.self) { option in
                        Text(option.displayName).tag(option)
                    }
                }
                .pickerStyle(MenuPickerStyle())
            }
        }
    }
    
    // MARK: - Funciones
    
    private func updateEvent() {
        let finalDate: Date
        if isAllDay {
            finalDate = selectedDate
        } else {
            let calendar = Calendar.current
            let dateComponents = calendar.dateComponents([.year, .month, .day], from: selectedDate)
            let timeComponents = calendar.dateComponents([.hour, .minute], from: startTime)
            finalDate = calendar.date(from: DateComponents(
                year: dateComponents.year,
                month: dateComponents.month,
                day: dateComponents.day,
                hour: timeComponents.hour,
                minute: timeComponents.minute
            )) ?? selectedDate
        }
        
        let timeString: String? = isAllDay ? nil : {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            if startTime != endTime {
                let endFormatter = DateFormatter()
                endFormatter.dateFormat = "HH:mm"
                return "\(formatter.string(from: startTime)) - \(endFormatter.string(from: endTime))"
            } else {
                return formatter.string(from: startTime)
            }
        }()
        
        var updatedEvent = event
        updatedEvent.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedEvent.date = finalDate
        updatedEvent.time = timeString
        updatedEvent.icon = selectedCategory.icon
        updatedEvent.description = description.isEmpty ? nil : description.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedEvent.location = location.isEmpty ? nil : location.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedEvent.notes = notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedEvent.isImportant = isImportant
        updatedEvent.participants = participants.isEmpty ? nil : participants.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Actualizar el evento en el DataStore
        dataStore.updateEvent(updatedEvent, in: trip)
        dismiss()
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    let sampleEvent = TripEvent(
        title: "Visita Sagrada Familia",
        date: Date(),
        time: "10:00",
        icon: "building.columns.fill",
        description: "Tour guiado por la basílica",
        location: "Sagrada Família",
        notes: "Recordar llevar cámara",
        isImportant: true
    )
    EditEventView(event: sampleEvent, trip: sampleTrip)
}