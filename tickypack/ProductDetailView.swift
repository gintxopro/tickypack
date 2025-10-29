//
//  ProductDetailView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct ProductDetailView: View {
    let product: ShopItem
    let trip: Trip
    let deliveryOption: ShopView.DeliveryOption
    @Environment(\.dismiss) private var dismiss
    @State private var selectedImageIndex = 0
    @State private var quantity = 1
    @State private var showingAllReviews = false
    @State private var selectedDeliveryOption: ShopView.DeliveryOption
    @State private var showingAmazonAuth = false
    @State private var isAmazonConnected = false
    @State private var showingPurchaseConfirmation = false
    @ObservedObject private var cartManager = CartManager.shared
    
    private var images: [String] {
        product.imageURLs.isEmpty ? (product.imageURL != nil ? [product.imageURL!] : []) : product.imageURLs
    }
    
    init(product: ShopItem, trip: Trip, deliveryOption: ShopView.DeliveryOption) {
        self.product = product
        self.trip = trip
        self.deliveryOption = deliveryOption
        self._selectedDeliveryOption = State(initialValue: deliveryOption)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    // Image carousel
                    imageCarouselSection
                    
                    // Product info
                    productInfoSection
                    
                    // Price and purchase
                    priceSection
                    
                    // Delivery info
                    deliverySection
                    
                    // Description
                    descriptionSection
                    
                    // Specifications
                    if !product.specifications.isEmpty {
                        specificationsSection
                    }
                    
                    // Features
                    if !product.features.isEmpty {
                        featuresSection
                    }
                    
                    // Reviews
                    reviewsSection
                    
                    // Purchase section
                    purchaseSection
                }
                .padding()
            }
            .navigationTitle("Producto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(.primary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Share functionality
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }
    
    // MARK: - Image Carousel
    private var imageCarouselSection: some View {
        VStack(spacing: 10) {
            TabView(selection: $selectedImageIndex) {
                ForEach(0..<images.count, id: \.self) { index in
                    AsyncImage(url: URL(string: images[index])) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .overlay(
                                Image(systemName: product.category.icon)
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                            )
                    }
                    .tag(index)
                }
            }
            .frame(height: 300)
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
            
            if images.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(0..<images.count, id: \.self) { index in
                            AsyncImage(url: URL(string: images[index])) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Rectangle()
                                    .fill(Color(.systemGray5))
                            }
                            .frame(width: 60, height: 60)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(selectedImageIndex == index ? Color.accentColor : Color.clear, lineWidth: 2)
                            )
                            .onTapGesture {
                                selectedImageIndex = index
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    // MARK: - Product Info
    private var productInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let brand = product.brand {
                Text(brand)
                    .font(.subheadline)
                    .foregroundColor(.accentColor)
                    .fontWeight(.medium)
            }
            
            Text(product.name)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.leading)
            
            if product.rating > 0 {
                HStack(spacing: 8) {
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= Int(product.rating) ? "star.fill" : "star")
                                .foregroundColor(.orange)
                                .font(.caption)
                        }
                    }
                    
                    Text(product.averageRating)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("(\(product.reviewCount) reviews)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if product.isEssential {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                    Text("Esencial para el viaje")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(6)
            }
        }
    }
    
    // MARK: - Price Section
    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 8) {
                Text(product.formattedPrice)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                if let originalPrice = product.formattedOriginalPrice {
                    Text(originalPrice)
                        .font(.subheadline)
                        .strikethrough()
                        .foregroundColor(.secondary)
                }
                
                if let discount = product.discountPercentage {
                    Text("-\(discount)%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .cornerRadius(4)
                }
                
                Spacer()
            }
            
            if !product.inStock {
                Text("Sin stock")
                    .font(.subheadline)
                    .foregroundColor(.red)
                    .fontWeight(.medium)
            } else if let stockCount = product.stockCount, stockCount < 10 {
                Text("Solo quedan \(stockCount) unidades")
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
    }
    
    // MARK: - Delivery Section
    private var deliverySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Elige tu opción de entrega")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("Puedes cambiar la opción específicamente para este producto")
                .font(.caption)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                selectableDeliveryOptionRow(
                    option: .home,
                    icon: "house.fill",
                    title: "Entrega a domicilio",
                    subtitle: "Recibe en \(product.deliveryDays) días antes del viaje",
                    additionalInfo: "Perfecto si necesitas el producto antes de partir",
                    available: product.deliveryAvailable
                )
                
                selectableDeliveryOptionRow(
                    option: .locker,
                    icon: "mappin.circle.fill",
                    title: "Locker en \(trip.destination)",
                    subtitle: product.lockerInfo?.address ?? "Disponible en lockers Amazon",
                    additionalInfo: "Ideal para productos pesados o que usarás en el destino",
                    available: product.lockerDeliveryAvailable
                )
            }
            
            // Información adicional según la selección
            selectedDeliveryInfo
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func selectableDeliveryOptionRow(option: ShopView.DeliveryOption, icon: String, title: String, subtitle: String, additionalInfo: String, available: Bool) -> some View {
        Button {
            if available {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedDeliveryOption = option
                }
            }
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(available ? (selectedDeliveryOption == option ? .accentColor : .primary) : .secondary)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(available ? .primary : .secondary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    Text(additionalInfo)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .italic()
                }
                
                Spacer()
                
                if available {
                    ZStack {
                        Circle()
                            .stroke(selectedDeliveryOption == option ? Color.accentColor : Color.secondary, lineWidth: 2)
                            .frame(width: 20, height: 20)
                        
                        if selectedDeliveryOption == option {
                            Circle()
                                .fill(Color.accentColor)
                                .frame(width: 12, height: 12)
                        }
                    }
                } else {
                    Text("No disponible")
                        .font(.caption)
                        .foregroundColor(.red)
                        .fontWeight(.medium)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(available ? (selectedDeliveryOption == option ? Color.accentColor.opacity(0.1) : Color(.systemBackground)) : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(selectedDeliveryOption == option ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!available)
    }
    
    private var selectedDeliveryInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch selectedDeliveryOption {
            case .home:
                if product.deliveryAvailable {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "truck.box")
                                .foregroundColor(.accentColor)
                            Text("Entrega a domicilio seleccionada")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        Text("• Recibirás el producto \(product.deliveryDays) días antes de tu viaje")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("• Podrás probarlo y prepararlo antes de partir")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("• Ideal si necesitas familiarizarte con el producto")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(8)
                    .background(Color.accentColor.opacity(0.05))
                    .cornerRadius(6)
                }
                
            case .locker:
                if product.lockerDeliveryAvailable, let lockerInfo = product.lockerInfo {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "mappin.circle")
                                .foregroundColor(.accentColor)
                            Text("Locker en \(trip.destination) seleccionado")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        Text("📍 \(lockerInfo.address)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("🕐 \(lockerInfo.openingHours)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if let instructions = lockerInfo.instructions {
                            Text("ℹ️ \(instructions)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Text("• Perfecto para productos pesados o voluminosos")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("• No tendrás que transportarlo en tu equipaje")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(8)
                    .background(Color.accentColor.opacity(0.05))
                    .cornerRadius(6)
                }
            }
        }
    }
    
    // MARK: - Description
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Descripción")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(product.detailedDescription ?? product.description ?? "")
                .font(.subheadline)
                .foregroundColor(.primary)
        }
    }
    
    // MARK: - Specifications
    private var specificationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Especificaciones")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(alignment: .leading, spacing: 8) {
                ForEach(product.specifications, id: \.self) { spec in
                    HStack {
                        Image(systemName: "checkmark")
                            .foregroundColor(.accentColor)
                            .font(.caption)
                        Text(spec)
                            .font(.subheadline)
                        Spacer()
                    }
                }
            }
        }
    }
    
    // MARK: - Features
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Características")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(alignment: .leading, spacing: 8) {
                ForEach(product.features, id: \.self) { feature in
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orange)
                            .font(.caption)
                        Text(feature)
                            .font(.subheadline)
                        Spacer()
                    }
                }
            }
        }
    }
    
    // MARK: - Reviews Section
    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Reviews de clientes")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if product.reviews.count > 3 {
                    Button("Ver todas") {
                        showingAllReviews = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.accentColor)
                }
            }
            
            if product.reviews.isEmpty {
                Text("Sin reviews todavía")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(Array(product.reviews.prefix(3))) { review in
                        ReviewRowView(review: review)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAllReviews) {
            AllReviewsView(product: product)
        }
    }
    
    // MARK: - Purchase Section
    private var purchaseSection: some View {
        VStack(spacing: 16) {
            // Price summary
            priceSummary
            
            // Purchase buttons
            purchaseButtons
            
            // Amazon integration info
            amazonIntegrationInfo
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 2)
        .sheet(isPresented: $showingAmazonAuth) {
            AmazonAuthView(isConnected: $isAmazonConnected)
        }
        .sheet(isPresented: $showingPurchaseConfirmation) {
            PurchaseConfirmationView(
                product: product,
                deliveryOption: selectedDeliveryOption,
                trip: trip
            )
        }
    }
    
    private var priceSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Resumen de compra")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            Divider()
            
            HStack {
                Text("Precio del producto")
                    .font(.subheadline)
                Spacer()
                Text(product.formattedPrice)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            if selectedDeliveryOption == .home {
                HStack {
                    Text("Envío a domicilio")
                        .font(.subheadline)
                    Spacer()
                    Text("Gratis")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                }
            } else {
                HStack {
                    Text("Envío a locker")
                        .font(.subheadline)
                    Spacer()
                    Text("Gratis")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                }
            }
            
            Divider()
            
            HStack {
                Text("Total")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Text(product.formattedPrice)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.accentColor)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private var purchaseButtons: some View {
        VStack(spacing: 12) {
            // Buy now with Amazon button
            Button {
                if isAmazonConnected {
                    showingPurchaseConfirmation = true
                } else {
                    showingAmazonAuth = true
                }
            } label: {
                HStack {
                    if isAmazonConnected {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "person.crop.circle.fill.badge.checkmark")
                            .foregroundColor(.white)
                    }
                    
                    Text(isAmazonConnected ? "Comprar ahora" : "Conectar con Amazon y comprar")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [Color.orange, Color.orange.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
            .disabled(!product.inStock)
            
            // Add to cart button (secondary)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if cartManager.isInCart(product: product, trip: trip, deliveryOption: selectedDeliveryOption) {
                        // Ya está en el carrito, no hacer nada o mostrar mensaje
                    } else {
                        cartManager.addToCart(product: product, trip: trip, deliveryOption: selectedDeliveryOption)
                    }
                }
            } label: {
                HStack {
                    let isInCart = cartManager.isInCart(product: product, trip: trip, deliveryOption: selectedDeliveryOption)
                    let quantity = cartManager.getQuantity(for: product, trip: trip, deliveryOption: selectedDeliveryOption)
                    
                    Image(systemName: isInCart ? "checkmark.circle.fill" : "cart.badge.plus")
                        .foregroundColor(isInCart ? .green : .accentColor)
                    
                    if isInCart && quantity > 1 {
                        Text("En carrito (\(quantity))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.green)
                    } else {
                        Text(isInCart ? "Añadido al carrito" : "Añadir al carrito")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(isInCart ? .green : .accentColor)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(cartManager.isInCart(product: product, trip: trip, deliveryOption: selectedDeliveryOption) ? Color.green.opacity(0.1) : Color.accentColor.opacity(0.1))
                .cornerRadius(8)
            }
            .disabled(!product.inStock)
        }
    }
    
    private var amazonIntegrationInfo: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "shield.lefthalf.filled")
                    .foregroundColor(.orange)
                    .font(.caption)
                Text("Compra segura a través de Amazon")
                    .font(.caption)
                    .fontWeight(.medium)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "checkmark")
                        .foregroundColor(.green)
                        .font(.caption2)
                    Text("Garantía de devolución de Amazon")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Image(systemName: "checkmark")
                        .foregroundColor(.green)
                        .font(.caption2)
                    Text("Protección del comprador")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Image(systemName: "checkmark")
                        .foregroundColor(.green)
                        .font(.caption2)
                    Text("Envío rápido y fiable")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(8)
        .background(Color.orange.opacity(0.05))
        .cornerRadius(6)
    }
}

// MARK: - Amazon Auth View
struct AmazonAuthView: View {
    @Binding var isConnected: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()
                
                // Amazon logo placeholder
                Image(systemName: "bag.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.orange)
                
                VStack(spacing: 16) {
                    Text("Conecta con Amazon")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Para completar tu compra, necesitas conectar tu cuenta de Amazon. Esto te permite:")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        benefitRow(icon: "creditcard.fill", text: "Usar tus métodos de pago guardados")
                        benefitRow(icon: "location.fill", text: "Acceso a tus direcciones de entrega")
                        benefitRow(icon: "shield.fill", text: "Protección completa del comprador")
                        benefitRow(icon: "arrow.2.squarepath", text: "Historial de pedidos unificado")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                Spacer()
                
                // Connect button
                Button {
                    connectToAmazon()
                } label: {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "person.crop.circle.badge.checkmark")
                                .foregroundColor(.white)
                        }
                        
                        Text(isLoading ? "Conectando..." : "Conectar con Amazon")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Color.orange, Color.orange.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                }
                .disabled(isLoading)
                
                Text("Tu información está protegida y nunca compartimos tus datos")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Autenticación")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func benefitRow(icon: String, text: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 20)
            Text(text)
                .font(.subheadline)
            Spacer()
        }
    }
    
    private func connectToAmazon() {
        isLoading = true
        
        // Simular autenticación con Amazon
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isLoading = false
            isConnected = true
            dismiss()
        }
    }
}

// MARK: - Purchase Confirmation View
struct PurchaseConfirmationView: View {
    let product: ShopItem
    let deliveryOption: ShopView.DeliveryOption
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
                
                VStack(spacing: 16) {
                    Text("¡Compra exitosa!")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Tu pedido ha sido procesado correctamente")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Detalles del pedido")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        orderDetailRow(title: "Producto", value: product.name)
                        orderDetailRow(title: "Precio", value: product.formattedPrice)
                        orderDetailRow(
                            title: "Entrega",
                            value: deliveryOption == .home ? "Domicilio" : "Locker en \(trip.destination)"
                        )
                        if deliveryOption == .home {
                            orderDetailRow(title: "Fecha estimada", value: "\(product.deliveryDays) días antes del viaje")
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Text("Continuar")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.accentColor)
                        .cornerRadius(12)
                }
            }
            .padding()
            .navigationTitle("Confirmación")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func orderDetailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Review Row
struct ReviewRowView: View {
    let review: ProductReview
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(review.userName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if review.verified {
                    Text("Compra verificada")
                        .font(.caption2)
                        .foregroundColor(.accentColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.1))
                        .cornerRadius(4)
                }
                
                Spacer()
                
                Text(review.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= review.rating ? "star.fill" : "star")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
            }
            
            Text(review.title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text(review.comment)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if review.helpful > 0 {
                HStack {
                    Button {
                        // Mark as helpful
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "hand.thumbsup")
                            Text("\(review.helpful) útiles")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - All Reviews View
struct AllReviewsView: View {
    let product: ShopItem
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(product.reviews) { review in
                        ReviewRowView(review: review)
                    }
                }
                .padding()
            }
            .navigationTitle("Todas las reviews")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    let sampleTrip = DataStore.shared.trips.first!
    let sampleProduct = ShopItem(
        name: "Adaptador Universal Premium",
        price: 12.99,
        category: .electronics,
        imageURL: "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=300&h=300&fit=crop",
        isEssential: true,
        description: "Adaptador universal compatible con más de 150 países"
    )
    ProductDetailView(product: sampleProduct, trip: sampleTrip, deliveryOption: .home)
}