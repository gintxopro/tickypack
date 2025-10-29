//
//  DocumentosView.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import SwiftUI

struct DocumentosView: View {
    let trip: Trip
    @State private var documents: [TripDocument] = []
    @State private var showingScanner = false
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                headerSection
                
                if documents.isEmpty {
                    emptyState
                } else {
                    documentsList
                }
                
                addDocumentButton
            }
            .padding()
        }
        .sheet(isPresented: $showingScanner) {
            // Placeholder for scanner integration
            Text("Escáner de documentos")
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.accentColor)
                    .font(.title2)
                
                Text("Documentos del Viaje")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            
            Text("Guarda y accede a tus documentos importantes: pasaporte, billetes, reservas y más.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.badge.plus")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("Aún no hay documentos")
                    .font(.headline)
                
                Text("Escanea o sube tus documentos para tenerlos a mano durante el viaje")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
    }
    
    private var documentsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(documents) { doc in
                HStack(spacing: 12) {
                    Image(systemName: doc.type.icon)
                        .font(.title2)
                        .foregroundColor(.accentColor)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(doc.name)
                            .font(.body)
                            .fontWeight(.medium)
                        Text(doc.type.rawValue)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
    
    private var addDocumentButton: some View {
        Button {
            showingScanner = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Escanear nuevo documento")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor.opacity(0.1))
            .foregroundColor(Color.accentColor)
            .cornerRadius(12)
        }
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    DocumentosView(trip: sampleTrip)
}
