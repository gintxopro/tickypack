//
//  ShopView.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import SwiftUI

struct ShopView: View {
    let trip: Trip
    @State private var shopItems: [ShopItem] = []
    @State private var selectedCategory: ShopCategory? = nil
    @State private var deliveryOption: DeliveryOption = .home
    @State private var searchText: String = ""
    
    enum DeliveryOption: String, CaseIterable, Codable {
        case home = "Entrega a domicilio"
        case locker = "Locker cerca del destino"
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .locker: return "mappin.circle.fill"
            }
        }
        
        var description: String {
            switch self {
            case .home: return "Recibe antes del viaje en tu dirección"
            case .locker: return "Recoge en un locker cerca de tu destino"
            }
        }
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Header
                headerSection
                
                // Search bar
                searchSection
                
                // Delivery options
                deliveryOptionsSection
                
                // Category filters
                categoryFiltersSection
                
                // Products grid
                productsGridSection
            }
            .padding()
        }
        .onAppear {
            loadSampleItems()
        }
    }
    
    private var headerSection: some View {
        Text("Compra todo lo que necesitas para tu viaje")
            .font(.subheadline)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
    
    private var searchSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
                .padding(.leading, 10)
            
            TextField("Buscar productos...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(.vertical, 10)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .padding(.trailing, 10)
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    private var deliveryOptionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Opciones de Entrega")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(DeliveryOption.allCases, id: \.rawValue) { option in
                    deliveryOptionCard(option)
                }
            }
        }
    }
    
    private func deliveryOptionCard(_ option: DeliveryOption) -> some View {
        Button {
            deliveryOption = option
        } label: {
            VStack(spacing: 8) {
                Image(systemName: option.icon)
                    .font(.title2)
                    .foregroundColor(deliveryOption == option ? .white : .accentColor)
                
                VStack(spacing: 4) {
                    Text(option.rawValue)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(deliveryOption == option ? .white : .primary)
                    
                    Text(option.description)
                        .font(.caption2)
                        .foregroundColor(deliveryOption == option ? .white.opacity(0.8) : .secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(deliveryOption == option ? Color.accentColor : Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var categoryFiltersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categorías")
                .font(.headline)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    categoryFilterButton(nil, title: "Todos")
                    
                    ForEach(ShopCategory.allCases) { category in
                        categoryFilterButton(category, title: category.rawValue)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func categoryFilterButton(_ category: ShopCategory?, title: String) -> some View {
        Button {
            selectedCategory = category
        } label: {
            HStack(spacing: 6) {
                if let category = category {
                    Image(systemName: category.icon)
                        .font(.caption)
                }
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selectedCategory == category ? Color.accentColor : Color(.systemGray6))
            .foregroundColor(selectedCategory == category ? .white : .primary)
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var productsGridSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            ForEach(filteredItems) { item in
                ShopItemCard(item: item, trip: trip, deliveryOption: deliveryOption)
            }
        }
    }
    
    private var filteredItems: [ShopItem] {
        var items = shopItems
        
        // Filtrar por categoría
        if let selectedCategory = selectedCategory {
            items = items.filter { $0.category == selectedCategory }
        }
        
        // Filtrar por texto de búsqueda
        if !searchText.isEmpty {
            items = items.filter { 
                $0.name.localizedCaseInsensitiveContains(searchText) || 
                ($0.description?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // Filtrar por disponibilidad según opción de entrega
        items = items.filter { item in
            switch deliveryOption {
            case .home:
                return item.deliveryAvailable
            case .locker:
                return item.lockerDeliveryAvailable
            }
        }
        
        return items
    }
    
    private func loadSampleItems() {
        // Crear productos con información completa
        var adaptador = ShopItem(
            name: "Adaptador Universal Premium",
            price: 12.99,
            category: .electronics,
            imageURL: "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=300&h=300&fit=crop",
            isEssential: true,
            description: "Compatible con más de 150 países"
        )
        adaptador.originalPrice = 19.99
        adaptador.brand = "TravelTech"
        adaptador.rating = 4.5
        adaptador.reviewCount = 234
        adaptador.detailedDescription = "Adaptador universal de alta calidad compatible con más de 150 países. Incluye puertos USB-A y USB-C para cargar todos tus dispositivos. Diseño compacto y seguro con protección contra sobrecargas."
        adaptador.specifications = ["Compatible con 150+ países", "2x USB-A + 1x USB-C", "Protección contra sobrecargas", "Certificaciones CE, FCC, RoHS"]
        adaptador.features = ["Diseño ultracompacto", "Carga rápida inteligente", "Indicador LED de estado"]
        adaptador.lockerInfo = LockerInfo(
            city: trip.destination,
            address: "Amazon Locker - Centro Comercial Principal",
            lockerCode: "TRV001",
            estimatedDeliveryDate: Calendar.current.date(byAdding: .day, value: 1, to: trip.startDate),
            openingHours: "24/7",
            instructions: "Usa el código que te enviaremos por SMS"
        )
        adaptador.reviews = [
            ProductReview(
                userName: "Carlos M.",
                rating: 5,
                title: "Perfecto para viajar",
                comment: "Muy útil y compacto. Lo he usado en 5 países diferentes sin problemas.",
                date: Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
                verified: true,
                helpful: 12
            ),
            ProductReview(
                userName: "Ana R.",
                rating: 4,
                title: "Buena calidad",
                comment: "Funciona bien, aunque es un poco grande para mi gusto.",
                date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
                verified: true,
                helpful: 3
            )
        ]
        
        var almohada = ShopItem(
            name: "Almohada de Viaje Memory Foam",
            price: 19.99,
            category: .travel,
            imageURL: "https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=300&h=300&fit=crop",
            description: "Espuma memoria, compacta"
        )
        almohada.brand = "ComfortTravel"
        almohada.rating = 4.2
        almohada.reviewCount = 156
        almohada.detailedDescription = "Almohada de viaje ergonómica con espuma de memoria que se adapta perfectamente a tu cuello. Incluye funda lavable y bolsa de transporte compacta."
        almohada.specifications = ["Espuma de memoria premium", "Funda extraíble lavable", "Bolsa de compresión incluida", "Peso: 300g"]
        almohada.features = ["Diseño ergonómico", "Material hipoalergénico", "Fácil de transportar"]
        
        var protectorSolar = ShopItem(
            name: "Protector Solar SPF50+ Resistente",
            price: 8.99,
            category: .toiletries,
            imageURL: "https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=300&h=300&fit=crop",
            isEssential: true,
            description: "Resistente al agua, 200ml"
        )
        protectorSolar.brand = "SunShield"
        protectorSolar.rating = 4.7
        protectorSolar.reviewCount = 89
        protectorSolar.stockCount = 7
        
        shopItems = [adaptador, almohada, protectorSolar]
    }
}

struct ShopItemCard: View {
    let item: ShopItem
    let trip: Trip
    let deliveryOption: ShopView.DeliveryOption
    @State private var isInCart = false
    @State private var showingProductDetail = false
    
    var body: some View {
        Button {
            showingProductDetail = true
        } label: {
            cardContent
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingProductDetail) {
            ProductDetailView(product: item, trip: trip, deliveryOption: deliveryOption)
        }
    }
    
    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Product image
            ZStack {
                if let imageURL = item.imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .overlay(
                                Image(systemName: item.category.icon)
                                    .font(.title)
                                    .foregroundColor(.secondary)
                            )
                    }
                } else {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .overlay(
                            Image(systemName: item.category.icon)
                                .font(.title)
                                .foregroundColor(.secondary)
                        )
                }
                
                if item.isEssential {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .padding(4)
                                .background(Color.white)
                                .cornerRadius(4)
                        }
                        Spacer()
                    }
                    .padding(4)
                }
            }
            .frame(height: 120)
            .cornerRadius(8)
            .clipped()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(2)
                
                if let description = item.description {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack {
                    Text(item.formattedPrice)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.accentColor)
                    
                    Spacer()
                }
            }
            
            // Delivery info
            HStack {
                Image(systemName: deliveryOption.icon)
                    .font(.caption2)
                Text(deliveryOption == .home ? "A casa" : "A locker")
                    .font(.caption2)
                Spacer()
            }
            .foregroundColor(.secondary)
            
            // Add to cart button
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isInCart.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: isInCart ? "checkmark" : "plus")
                        .font(.caption)
                    Text(isInCart ? "Agregado" : "Agregar")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isInCart ? .green.opacity(0.1) : Color.accentColor.opacity(0.1))
                .foregroundColor(isInCart ? .green : .accentColor)
                .cornerRadius(8)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    ShopView(trip: sampleTrip)
}