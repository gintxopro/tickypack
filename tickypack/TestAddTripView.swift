//
//  TestAddTripView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct TestAddTripView: View {
    @State private var destination = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Test") {
                    TextField("Destino", text: $destination)
                }
                
                // Test: Esta sección debería aparecer cuando hay destino
                if !destination.isEmpty {
                    Section("✅ FUNCIONA - Planifica tu viaje") {
                        HStack {
                            Image(systemName: "airplane.circle.fill")
                                .foregroundColor(.blue)
                            Text("¿Ya tienes cómo ir?")
                            Spacer()
                        }
                        
                        HStack {
                            Image(systemName: "bed.double.circle.fill")
                                .foregroundColor(.green)
                            Text("¿Ya tienes dónde alojarte?")
                            Spacer()
                        }
                    }
                }
                
                Section("Debug Info") {
                    Text("Destino: '\(destination)'")
                    Text("¿Destino vacío?: \(destination.isEmpty ? "SÍ" : "NO")")
                    Text("¿Debería mostrar botones?: \(!destination.isEmpty ? "SÍ" : "NO")")
                }
            }
            .navigationTitle("Test Nuevo Viaje")
        }
    }
}

#Preview {
    TestAddTripView()
}