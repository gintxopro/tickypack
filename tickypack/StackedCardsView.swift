//
//  StackedCardsView.swift
//  tickypack
//
//  Created by OnePack on 23/10/25.
//

import SwiftUI

struct StackedCardsView: View {
    let trips: [Trip]
    @State private var expandedCardId: UUID?
    @State private var navigationPath = NavigationPath()
    @Namespace private var animation
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                ForEach(Array(trips.enumerated()), id: \.element.id) { index, trip in
                    let isExpanded = expandedCardId == trip.id
                    let isAnyExpanded = expandedCardId != nil
                    
                    NavigationLink(value: trip) {
                        CompactTripCard(
                            trip: trip,
                            isExpanded: isExpanded,
                            cardColor: cardColor(for: index),
                            isFrontCard: index == trips.count - 1,
                            onNavigate: {
                                // Navegar sin cerrar la expansión
                            },
                            onCollapse: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    expandedCardId = nil
                                }
                            }
                        )
                        .offset(y: offsetForCard(at: index, isExpanded: isExpanded, isAnyExpanded: isAnyExpanded, containerHeight: geometry.size.height))
                        .zIndex(zIndexForCard(at: index, isExpanded: isExpanded))
                        .opacity(opacityForCard(at: index, isAnyExpanded: isAnyExpanded, isExpanded: isExpanded))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                if isExpanded {
                                    expandedCardId = nil
                                } else {
                                    expandedCardId = trip.id
                                }
                                HapticManager.shared.impact(style: .medium)
                            }
                        }
                    )
                    .padding(.horizontal, 20)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 0)
            .navigationDestination(for: Trip.self) { trip in
                TripDashboardView(trip: trip)
            }
        }
    }
    
    // Calcula el offset vertical para cada tarjeta (desde abajo hacia arriba)
    private func offsetForCard(at index: Int, isExpanded: Bool, isAnyExpanded: Bool, containerHeight: CGFloat) -> CGFloat {
        let compactOffset: CGFloat = 90 // Espacio entre tarjetas apiladas (se ven las dos líneas de texto)
        let totalCards = trips.count
        let reverseIndex = totalCards - 1 - index // Invertir para apilar desde abajo
        let isFrontCard = index == totalCards - 1
        
        if isExpanded {
            // Centrar la tarjeta expandida en medio de la pantalla
            let expandedHeight: CGFloat = 450 // Altura aproximada de tarjeta expandida
            let centerOffset = -(containerHeight / 2) + (expandedHeight / 2)
            return centerOffset
        } else if isAnyExpanded {
            // Mantener posición normal de tarjetas no expandidas
            return -CGFloat(reverseIndex) * compactOffset
        }
        
        // Modo normal: apilamiento desde abajo
        // Si es la tarjeta frontal, no tiene padding extra, no necesita ajuste
        // Si es otra tarjeta, tiene 100pts de padding extra, compensar con 84pts menos de offset
        if isFrontCard {
            return -CGFloat(reverseIndex) * compactOffset
        } else {
            return -CGFloat(reverseIndex) * compactOffset + 84
        }
    }
    
    // Genera un color de tarjeta basado en el índice
    private func cardColor(for index: Int) -> Color {
        let colors: [Color] = [
            Color(red: 1.0, green: 1.0, blue: 1.0),      // Blanco puro
            Color(red: 0.98, green: 0.98, blue: 0.96),   // Blanco marfil
            Color(red: 0.96, green: 0.96, blue: 0.98),   // Blanco azulado
            Color(red: 0.98, green: 0.97, blue: 0.95),   // Blanco cálido
            Color(red: 0.97, green: 0.98, blue: 0.97),   // Blanco verdoso
            Color(red: 0.99, green: 0.97, blue: 0.98),   // Blanco rosado
        ]
        return colors[index % colors.count]
    }
    
    // Calcula el z-index para cada tarjeta
    private func zIndexForCard(at index: Int, isExpanded: Bool) -> Double {
        if isExpanded {
            return 1000.0 // La tarjeta expandida siempre está al frente
        }
        // La última tarjeta (mayor index) debe tener el z-index más alto (estar al frente)
        return Double(index)
    }
    
    // Calcula la opacidad para cada tarjeta
    private func opacityForCard(at index: Int, isAnyExpanded: Bool, isExpanded: Bool) -> Double {
        // Todas las tarjetas mantienen opacidad completa
        return 1.0
    }
    
}

#Preview {
    NavigationView {
        ZStack {
            // Fondo con gradiente
            LinearGradient(
                colors: [Color(red: 0.0, green: 0.3, blue: 0.6), Color(red: 0.0, green: 0.5, blue: 0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header simulado
                VStack(spacing: 4) {
                    Text("ONEPACK")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                    
                    Text("¡Hola Iñigo!")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                    
                    Button {} label: {
                        HStack {
                            Image(systemName: "plus")
                            Text("Nuevo viaje")
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.91, green: 0.2, blue: 0.55), Color(red: 1.0, green: 0.6, blue: 0.2)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                    }
                    .padding(.top, 8)
                }
                .frame(height: 220)
                
                // Tarjetas apiladas
                StackedCardsView(trips: [
                    Trip(
                        name: "Fin de semana en Barcelona",
                        destination: "Barcelona",
                        startDate: Calendar.current.date(byAdding: .day, value: 5, to: Date())!,
                        endDate: Calendar.current.date(byAdding: .day, value: 7, to: Date())!,
                        type: .vacation
                    ),
                    Trip(
                        name: "Viaje romántico a París",
                        destination: "París",
                        startDate: Calendar.current.date(byAdding: .day, value: 15, to: Date())!,
                        endDate: Calendar.current.date(byAdding: .day, value: 20, to: Date())!,
                        type: .romantic
                    ),
                    Trip(
                        name: "Conferencia Tecnológica",
                        destination: "San Francisco",
                        startDate: Calendar.current.date(byAdding: .day, value: 30, to: Date())!,
                        endDate: Calendar.current.date(byAdding: .day, value: 33, to: Date())!,
                        type: .business
                    )
                ])
            }
        }
        .navigationBarHidden(true)
    }
}
