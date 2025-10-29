//
//  TripsViewNew.swift
//  tickypack
//
//  Created by OnePack on 23/10/25.
//

import SwiftUI

struct TripsView: View {
    @StateObject private var dataStore = DataStore.shared
    @State private var showingAddTrip = false
    @State private var showingWallpaperPicker = false
    @AppStorage("selectedWallpaperIndex") private var selectedWallpaperIndex = 0
    
    // Dynamic backgrounds with images and gradients
    let wallpapers: [LinearGradient] = [
        // Nueva York (rascacielos/ciudad)
        LinearGradient(
            colors: [Color(red: 0.1, green: 0.15, blue: 0.25), Color(red: 0.2, green: 0.3, blue: 0.45), Color(red: 0.3, green: 0.4, blue: 0.55)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        ),
        // París (romántico/atardecer)
        LinearGradient(
            colors: [Color(red: 0.95, green: 0.5, blue: 0.3), Color(red: 0.9, green: 0.6, blue: 0.4), Color(red: 0.85, green: 0.7, blue: 0.5)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        ),
        // Tokio (noche/neon)
        LinearGradient(
            colors: [Color(red: 0.15, green: 0.05, blue: 0.2), Color(red: 0.25, green: 0.15, blue: 0.35), Color(red: 0.35, green: 0.25, blue: 0.45)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        ),
        // Donostia (océano/playa)
        LinearGradient(
            colors: [Color(red: 0.0, green: 0.4, blue: 0.7), Color(red: 0.1, green: 0.6, blue: 0.85), Color(red: 0.2, green: 0.75, blue: 0.95)],
            startPoint: .top, endPoint: .bottom
        ),
        // Islandia (auroras/frío)
        LinearGradient(
            colors: [Color(red: 0.1, green: 0.3, blue: 0.4), Color(red: 0.2, green: 0.5, blue: 0.6), Color(red: 0.3, green: 0.65, blue: 0.75)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        ),
        // Bali (tropical/verde)
        LinearGradient(
            colors: [Color(red: 0.1, green: 0.4, blue: 0.3), Color(red: 0.2, green: 0.6, blue: 0.4), Color(red: 0.3, green: 0.75, blue: 0.5)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        ),
        // Santorini (azul/blanco mediterráneo)
        LinearGradient(
            colors: [Color(red: 0.3, green: 0.6, blue: 0.9), Color(red: 0.5, green: 0.75, blue: 0.95), Color(red: 0.7, green: 0.85, blue: 1.0)],
            startPoint: .top, endPoint: .bottom
        ),
        // Dubai (dorado/desierto)
        LinearGradient(
            colors: [Color(red: 0.9, green: 0.7, blue: 0.3), Color(red: 0.95, green: 0.8, blue: 0.5), Color(red: 1.0, green: 0.85, blue: 0.6)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo con imagen de destino
                destinationBackground
                    .ignoresSafeArea(.all)
                
                VStack(spacing: 0) {
                    // Lista de viajes - takes most space
                    tripsList
                    
                    // Header en la parte inferior (fixed position)
                    header
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingAddTrip) {
            AddTripView()
        }
        .sheet(isPresented: $showingWallpaperPicker) {
            SimpleWallpaperPicker()
        }
    }
    
    // MARK: - Destination Background
    private var destinationBackground: some View {
        ZStack {
            // Base gradient
            wallpapers[selectedWallpaperIndex]
            
            // Large SF Symbol as "image"
            Image(systemName: backgroundIcon)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(0.15)
                .blur(radius: 3)
        }
    }
    
    private var backgroundIcon: String {
        switch selectedWallpaperIndex {
        case 0: return "building.2.fill"  // Nueva York
        case 1: return "theatermasks.fill"  // París
        case 2: return "building.columns.fill"  // Tokio
        case 3: return "water.waves"  // Donostia
        case 4: return "snowflake"  // Islandia
        case 5: return "leaf.fill"  // Bali
        case 6: return "house.fill"  // Santorini
        case 7: return "sun.max.fill"  // Dubai
        default: return "globe.americas.fill"
        }
    }
    
    private var header: some View {
        VStack(spacing: 4) {
            // Logo
            Text("ONEPACK")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                .kerning(1.2)
                .padding(.top, 16)
            
            // Saludo
            Text("¡Hola Iñigo!")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                .kerning(0.8)
                .padding(.top, 2)
            
            // Botón nuevo viaje
            Button {
                showingAddTrip = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                    Text("Nuevo viaje")
                        .font(.system(size: 16, weight: .semibold))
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
                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
            }
            .padding(.top, 8)
            .padding(.bottom, 20)
            
            // Botón cambiar fondo (ahora en la esquina inferior)
            HStack {
                Spacer()
                Button {
                    showingWallpaperPicker = true
                } label: {
                    Image(systemName: "photo.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Color.black.opacity(0.3))
                        )
                }
                .padding(.trailing, 16)
                .padding(.bottom, 8)
            }
        }
        .frame(maxWidth: .infinity)
        // No background here - let the continuous gradient show through
    }
    
    private var tripsList: some View {
        Group {
            if dataStore.trips.isEmpty {
                // Estado vacío
                VStack(spacing: 20) {
                    Image(systemName: "checklist")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)
                    
                    Text("No tienes checklists")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)
                    
                    Text("¡Crea tu primer viaje y organiza tus tareas!")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                    
                    Button("Nuevo viaje") {
                        showingAddTrip = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 60)
            } else {
                // Tarjetas estilo Apple Wallet
                let upcomingTrips = dataStore.trips
                    .filter { $0.isUpcoming }
                    .sorted { $0.daysRemaining < $1.daysRemaining }
                
                WalletStyleCardsView(trips: upcomingTrips)
            }
        }
    }
}

#Preview {
    TripsView()
}
