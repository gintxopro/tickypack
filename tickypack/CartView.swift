//
//  CartView.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import SwiftUI

struct CartView: View {
    @ObservedObject private var cartManager = CartManager.shared
    @State private var showingCheckout = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if cartManager.isEmpty {
                    emptyCartView
                } else {
                    cartContentView
                }
            }
            .navigationTitle("Carrito")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Empty Cart
    private var emptyCartView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "cart")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                Text("Tu carrito está vacío")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Explora nuestros productos y añade los que necesites para tu viaje")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Cart Content
    private var cartContentView: some View {
        VStack(spacing: 0) {
            // Cart items
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(cartManager.items) { item in
                        CartItemRow(item: item)
                    }
                }
                .padding()
            }
            
            Divider()
            
            // Cart summary and checkout
            cartSummaryView
        }
    }
    
    // MARK: - Cart Summary
    private var cartSummaryView: some View {
        VStack(spacing: 16) {
            // Total summary
            VStack(spacing: 8) {
                HStack {
                    Text("Total de productos")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(cartManager.totalItems) productos")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Total a pagar")
                        .font(.headline)
                        .fontWeight(.bold)
                    Spacer()
                    Text(cartManager.formattedTotalPrice)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.accentColor)
                }
            }
            
            // Checkout button
            Button {
                showingCheckout = true
            } label: {
                HStack {
                    Image(systemName: "creditcard.fill")
                        .foregroundColor(.white)
                    Text("Proceder al pago")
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
        }
        .padding()
        .background(Color(.systemGray6))
        .sheet(isPresented: $showingCheckout) {
            CheckoutView(cartItems: cartManager.items)
        }
    }
}

// MARK: - Cart Item Row
struct CartItemRow: View {
    let item: CartItem
    @ObservedObject private var cartManager = CartManager.shared
    @State private var showingProductDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Product info
            HStack(spacing: 12) {
                // Product image
                AsyncImage(url: URL(string: item.product.imageURL ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .overlay(
                            Image(systemName: item.product.category.icon)
                                .font(.title2)
                                .foregroundColor(.secondary)
                        )
                }
                .frame(width: 80, height: 80)
                .cornerRadius(8)
                .onTapGesture {
                    showingProductDetail = true
                }
                
                // Product details
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.product.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .lineLimit(2)
                    
                    if let brand = item.product.brand {
                        Text(brand)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Text("Para: \(item.trip.name)")
                        .font(.caption)
                        .foregroundColor(.accentColor)
                    
                    HStack(spacing: 4) {
                        Image(systemName: item.deliveryOption.icon)
                            .font(.caption2)
                        Text(item.deliveryOption == .home ? "A casa" : "A locker")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                    
                    Spacer()
                }
                
                Spacer()
                
                // Price and quantity
                VStack(alignment: .trailing, spacing: 8) {
                    Text(item.product.formattedPrice)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if item.quantity > 1 {
                        Text("x\(item.quantity)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(item.formattedTotalPrice)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.accentColor)
                }
            }
            
            // Quantity and actions
            HStack {
                // Quantity controls
                HStack(spacing: 8) {
                    Button {
                        cartManager.updateQuantity(for: item, quantity: item.quantity - 1)
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .disabled(item.quantity <= 1)
                    
                    Text("\(item.quantity)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .frame(minWidth: 30)
                    
                    Button {
                        cartManager.updateQuantity(for: item, quantity: item.quantity + 1)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.accentColor)
                    }
                }
                
                Spacer()
                
                // Remove button
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        cartManager.removeFromCart(item)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                            .font(.caption)
                        Text("Eliminar")
                            .font(.caption)
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(6)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
        .sheet(isPresented: $showingProductDetail) {
            ProductDetailView(product: item.product, trip: item.trip, deliveryOption: item.deliveryOption)
        }
    }
}

// MARK: - Checkout View
struct CheckoutView: View {
    let cartItems: [CartItem]
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var cartManager = CartManager.shared
    @State private var showingSuccess = false
    
    var totalPrice: String {
        let total = cartItems.reduce(0) { $0 + $1.totalPrice }
        return String(format: "%.2f€", total)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "creditcard.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.orange)
                
                VStack(spacing: 16) {
                    Text("Procesar pago")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Total: \(totalPrice)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.accentColor)
                    
                    Text("Se procesarán \(cartItems.count) productos a través de Amazon")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
                
                Button {
                    processPayment()
                } label: {
                    Text("Pagar con Amazon")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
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
                
                Spacer()
            }
            .padding()
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingSuccess) {
            CheckoutSuccessView()
        }
    }
    
    private func processPayment() {
        // Simular procesamiento de pago
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            cartManager.clearCart()
            showingSuccess = true
            dismiss()
        }
    }
}

// MARK: - Checkout Success View
struct CheckoutSuccessView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            VStack(spacing: 16) {
                Text("¡Compra exitosa!")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Tus productos han sido pedidos exitosamente y serán entregados según las opciones seleccionadas")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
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
    }
}

#Preview {
    CartView()
}