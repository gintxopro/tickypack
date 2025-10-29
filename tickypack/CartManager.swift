//
//  CartManager.swift
//  tickypack
//
//  Created by LURLAB on 19/10/25.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Cart Item
struct CartItem: Identifiable, Codable {
    let id = UUID()
    let product: ShopItem
    let trip: Trip
    let deliveryOption: ShopView.DeliveryOption
    var quantity: Int = 1
    let dateAdded: Date = Date()
    
    init(product: ShopItem, trip: Trip, deliveryOption: ShopView.DeliveryOption, quantity: Int = 1) {
        self.product = product
        self.trip = trip
        self.deliveryOption = deliveryOption
        self.quantity = quantity
    }
    
    var totalPrice: Double {
        return product.price * Double(quantity)
    }
    
    var formattedTotalPrice: String {
        return String(format: "%.2f€", totalPrice)
    }
}

// MARK: - Cart Manager
@MainActor
class CartManager: ObservableObject {
    @Published var items: [CartItem] = []
    
    static let shared = CartManager()
    
    private init() {}
    
    // MARK: - Cart Operations
    
    var totalItems: Int {
        return items.reduce(0) { $0 + $1.quantity }
    }
    
    var totalPrice: Double {
        return items.reduce(0) { $0 + $1.totalPrice }
    }
    
    var formattedTotalPrice: String {
        return String(format: "%.2f€", totalPrice)
    }
    
    var isEmpty: Bool {
        return items.isEmpty
    }
    
    func addToCart(product: ShopItem, trip: Trip, deliveryOption: ShopView.DeliveryOption, quantity: Int = 1) {
        // Verificar si el producto ya existe con la misma opción de entrega
        if let existingIndex = items.firstIndex(where: { 
            $0.product.id == product.id && 
            $0.trip.id == trip.id && 
            $0.deliveryOption == deliveryOption 
        }) {
            // Incrementar cantidad del producto existente
            items[existingIndex].quantity += quantity
        } else {
            // Agregar nuevo item al carrito
            let newItem = CartItem(
                product: product,
                trip: trip,
                deliveryOption: deliveryOption,
                quantity: quantity
            )
            items.append(newItem)
        }
    }
    
    func removeFromCart(_ item: CartItem) {
        items.removeAll { $0.id == item.id }
    }
    
    func updateQuantity(for item: CartItem, quantity: Int) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            if quantity > 0 {
                items[index].quantity = quantity
            } else {
                removeFromCart(item)
            }
        }
    }
    
    func clearCart() {
        items.removeAll()
    }
    
    func isInCart(product: ShopItem, trip: Trip, deliveryOption: ShopView.DeliveryOption) -> Bool {
        return items.contains { 
            $0.product.id == product.id && 
            $0.trip.id == trip.id && 
            $0.deliveryOption == deliveryOption 
        }
    }
    
    func getQuantity(for product: ShopItem, trip: Trip, deliveryOption: ShopView.DeliveryOption) -> Int {
        return items.first { 
            $0.product.id == product.id && 
            $0.trip.id == trip.id && 
            $0.deliveryOption == deliveryOption 
        }?.quantity ?? 0
    }
}