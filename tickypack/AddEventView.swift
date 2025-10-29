//
//  AddEventView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct AddEventView: View {
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataStore = DataStore.shared
    
    // Estados del formulario
    @State private var title: String = ""
    @State private var selectedDate: Date = Date()
    @State private var isAllDay: Bool = false
    @State private var startTime: Date = Date()
    @State private var endTime: Date = Date()
    @State private var selectedCategory: EventCategory = .activity
    @State private var location: String = ""
    @State private var description: String = ""
    @State private var notes: String = ""
    @State private var isImportant: Bool = false
    @State private var reminderEnabled: Bool = false
    @State private var reminderTime: ReminderTime = .fifteenMinutes
    @State private var repeatEvent: RepeatOption = .never
    @State private var participants: String = ""
    
    // Estados de UI
    @State private var showingDatePicker = false
    @State private var showingCategoryPicker = false
    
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
    
    init(trip: Trip, preselectedDate: Date? = nil) {
        self.trip = trip
        if let date = preselectedDate {
            _selectedDate = State(initialValue: date)
            _startTime = State(initialValue: date)
            _endTime = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: date) ?? date)
        } else {
            let now = Date()
            _selectedDate = State(initialValue: now)
            _startTime = State(initialValue: now)
            _endTime = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: now) ?? now)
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
            .navigationTitle("Nuevo Evento")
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
                        saveEvent()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(themeColor)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    // MARK: - Secciones del formulario
    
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
    
    private func saveEvent() {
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
        
        let newEvent = TripEvent(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            date: finalDate,
            time: timeString,
            icon: selectedCategory.icon,
            description: description.isEmpty ? nil : description.trimmingCharacters(in: .whitespacesAndNewlines),
            location: location.isEmpty ? nil : location.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines),
            isImportant: isImportant,
            participants: participants.isEmpty ? nil : participants.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        // Guardar el evento en el DataStore
        dataStore.addEvent(newEvent, to: trip)
        dismiss()
    }
}

// MARK: - Enums de apoyo

enum EventCategory: String, CaseIterable, Identifiable {
    case flight = "Vuelo"
    case accommodation = "Alojamiento"
    case transport = "Transporte"
    case activity = "Actividad"
    case meal = "Comida"
    case shopping = "Compras"
    case meeting = "Reunión"
    case health = "Salud"
    case entertainment = "Entretenimiento"
    case other = "Otros"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .flight: return "airplane"
        case .accommodation: return "building.2.fill"
        case .transport: return "car.fill"
        case .activity: return "figure.walk"
        case .meal: return "fork.knife"
        case .shopping: return "bag.fill"
        case .meeting: return "person.2.fill"
        case .health: return "cross.fill"
        case .entertainment: return "ticket.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .flight: return "blue"
        case .accommodation: return "green"
        case .transport: return "orange"
        case .activity: return "purple"
        case .meal: return "red"
        case .shopping: return "pink"
        case .meeting: return "blue"
        case .health: return "red"
        case .entertainment: return "yellow"
        case .other: return "gray"
        }
    }
}

enum ReminderTime: CaseIterable {
    case fiveMinutes, fifteenMinutes, thirtyMinutes, oneHour, twoHours, oneDay
    
    var displayName: String {
        switch self {
        case .fiveMinutes: return "5 minutos antes"
        case .fifteenMinutes: return "15 minutos antes"
        case .thirtyMinutes: return "30 minutos antes"
        case .oneHour: return "1 hora antes"
        case .twoHours: return "2 horas antes"
        case .oneDay: return "1 día antes"
        }
    }
}

enum RepeatOption: CaseIterable {
    case never, daily, weekly, monthly, yearly
    
    var displayName: String {
        switch self {
        case .never: return "Nunca"
        case .daily: return "Cada día"
        case .weekly: return "Cada semana"
        case .monthly: return "Cada mes"
        case .yearly: return "Cada año"
        }
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    AddEventView(trip: sampleTrip)
}