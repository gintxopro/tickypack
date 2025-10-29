//
//  WallpaperPickerView.swift
//  tickypack
//
//  Created by LURLAB on 23/10/25.
//

import SwiftUI

struct WallpaperPickerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var wallpaperManager = WallpaperManager.shared
    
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
                        ForEach(WallpaperType.allCases, id: \.self) { wallpaper in
                            WallpaperOptionCard(
                                wallpaper: wallpaper,
                                isSelected: wallpaperManager.selectedWallpaper == wallpaper
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    wallpaperManager.selectedWallpaper = wallpaper
                                }
                                
                                // Haptic feedback
                                let generator = UIImpactFeedbackGenerator(style: .medium)
                                generator.impactOccurred()
                                
                                // Auto-cerrar después de un delay
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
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

struct WallpaperOptionCard: View {
    let wallpaper: WallpaperType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                // Preview del wallpaper con imagen real
                ZStack {
                    AsyncImage(url: URL(string: wallpaper.imageURL)) { phase in
                        switch phase {
                        case .empty:
                            wallpaper.gradient
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure(_):
                            wallpaper.gradient
                        @unknown default:
                            wallpaper.gradient
                        }
                    }
                    
                    // Icon con fondo semitransparente
                    VStack {
                        Spacer()
                        Image(systemName: wallpaper.icon)
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color.black.opacity(0.3))
                            )
                            .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                        Spacer()
                    }
                    
                    // Checkmark si está seleccionado
                    if isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.white)
                                    .background(
                                        Circle()
                                            .fill(Color.green)
                                            .frame(width: 32, height: 32)
                                    )
                                    .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .frame(height: 140)
                .cornerRadius(12)
                
                // Nombre
                Text(wallpaper.rawValue)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .bold : .medium)
                    .foregroundColor(.primary)
                    .padding(.vertical, 8)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(
                        color: isSelected ? Color.blue.opacity(0.3) : Color.black.opacity(0.1),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: 2
                    )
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
    WallpaperPickerView()
}
