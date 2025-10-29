//
//  SimpleWallpaperPicker.swift
//  tickypack
//
//  Created by LURLAB on 23/10/25.
//

import SwiftUI

struct SimpleWallpaperPicker: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedWallpaperIndex") private var selectedWallpaperIndex = 0
    
    let wallpaperNames = ["Océano", "Cielo", "Ciudad Nocturna", "Montañas", "Atardecer", "Bosque", "Desierto", "Playa"]
    let wallpaperIcons = ["water.waves", "cloud.sun.fill", "building.2.fill", "mountain.2.fill", "sunset.fill", "tree.fill", "sun.max.fill", "beach.umbrella.fill"]
    
    let wallpapers: [LinearGradient] = [
        LinearGradient(colors: [Color(red: 0.0, green: 0.3, blue: 0.6), Color(red: 0.0, green: 0.5, blue: 0.8), Color(red: 0.2, green: 0.7, blue: 0.9)], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(red: 0.4, green: 0.7, blue: 1.0), Color(red: 0.6, green: 0.85, blue: 1.0), Color(red: 0.8, green: 0.95, blue: 1.0)], startPoint: .top, endPoint: .bottom),
        LinearGradient(colors: [Color(red: 0.05, green: 0.05, blue: 0.15), Color(red: 0.1, green: 0.1, blue: 0.25), Color(red: 0.15, green: 0.2, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(red: 0.3, green: 0.4, blue: 0.5), Color(red: 0.5, green: 0.6, blue: 0.7), Color(red: 0.7, green: 0.8, blue: 0.85)], startPoint: .top, endPoint: .bottom),
        LinearGradient(colors: [Color(red: 1.0, green: 0.4, blue: 0.2), Color(red: 1.0, green: 0.6, blue: 0.3), Color(red: 0.9, green: 0.7, blue: 0.5)], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(red: 0.1, green: 0.3, blue: 0.2), Color(red: 0.2, green: 0.5, blue: 0.3), Color(red: 0.3, green: 0.6, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(red: 0.9, green: 0.7, blue: 0.4), Color(red: 0.95, green: 0.8, blue: 0.5), Color(red: 1.0, green: 0.85, blue: 0.6)], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(red: 0.0, green: 0.7, blue: 0.9), Color(red: 0.2, green: 0.8, blue: 0.95), Color(red: 0.9, green: 0.95, blue: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
    ]
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Elige tu fondo favorito")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.top)
                    
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(0..<wallpapers.count, id: \.self) { index in
                            WallpaperCard(
                                gradient: wallpapers[index],
                                name: wallpaperNames[index],
                                icon: wallpaperIcons[index],
                                isSelected: selectedWallpaperIndex == index
                            ) {
                                selectedWallpaperIndex = index
                                HapticManager.shared.selection()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    dismiss()
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Fondos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct WallpaperCard: View {
    let gradient: LinearGradient
    let name: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                ZStack {
                    gradient
                    
                    Image(systemName: icon)
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)
                    
                    if isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.white)
                                    .background(Circle().fill(Color.green).frame(width: 32, height: 32))
                                    .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .frame(height: 140)
                .cornerRadius(12)
                
                Text(name)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .bold : .medium)
                    .foregroundColor(.primary)
                    .padding(.vertical, 8)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: isSelected ? Color.blue.opacity(0.3) : Color.black.opacity(0.1), radius: isSelected ? 8 : 4, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 3)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SimpleWallpaperPicker()
}
