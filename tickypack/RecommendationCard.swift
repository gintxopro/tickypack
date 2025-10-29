//
//  RecommendationCard.swift
//  tickypack
//
//  Created by LURLAB on 16/10/25.
//

import SwiftUI

struct RecommendationCard: View {
    @State var recommendation: TravelRecommendation
    @State private var isBookmarked: Bool = false
    
    init(recommendation: TravelRecommendation) {
        self.recommendation = recommendation
        self._isBookmarked = State(initialValue: recommendation.isBookmarked)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image section
            imageSection
            
            // Content section
            contentSection
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        .onTapGesture {
            // TODO: Navigate to detail view
        }
    }
    
    private var imageSection: some View {
        ZStack {
            // Placeholder image with gradient
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [categoryColor.opacity(0.3), categoryColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
            
            // Category icon overlay
            VStack {
                HStack {
                    categoryBadge
                    Spacer()
                    bookmarkButton
                }
                .padding()
                
                Spacer()
                
                // Location indicator
                HStack {
                    Spacer()
                    locationBadge
                }
                .padding()
            }
        }
        .cornerRadius(16, corners: [.topLeft, .topRight])
    }
    
    private var categoryBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: recommendation.category.icon)
                .font(.caption2)
            Text(recommendation.category.rawValue)
                .font(.caption2)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.black.opacity(0.7))
        .foregroundColor(.white)
        .cornerRadius(12)
    }
    
    private var bookmarkButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isBookmarked.toggle()
                recommendation.isBookmarked = isBookmarked
            }
        } label: {
            Image(systemName: isBookmarked ? "heart.fill" : "heart")
                .font(.system(size: 18))
                .foregroundColor(isBookmarked ? .red : .white)
        }
        .padding(8)
        .background(Color.black.opacity(0.7))
        .cornerRadius(20)
    }
    
    private var locationBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "location.fill")
                .font(.caption2)
            Text(recommendation.location)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.white.opacity(0.9))
        .foregroundColor(.primary)
        .cornerRadius(12)
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title and rating
            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(2)
                
                if let rating = recommendation.rating {
                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= Int(rating) ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                        Text(String(format: "%.1f", rating))
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Description
            Text(recommendation.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)
            
            // Tags
            if !recommendation.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(recommendation.tags.prefix(4), id: \.self) { tag in
                            tagView(tag)
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
            
            // Bottom info
            bottomInfoSection
        }
        .padding()
    }
    
    private func tagView(_ tag: String) -> some View {
        Text(tag)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(categoryColor.opacity(0.15))
            .foregroundColor(categoryColor)
            .cornerRadius(8)
    }
    
    private var bottomInfoSection: some View {
        HStack {
            // Duration
            if let duration = recommendation.estimatedDuration {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text(duration)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Price range
            if let priceRange = recommendation.priceRange {
                Text(priceRange.rawValue)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(priceColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(priceColor.opacity(0.15))
                    .cornerRadius(8)
            }
        }
    }
    
    private var categoryColor: Color {
        switch recommendation.category {
        case .monument: return .brown
        case .restaurant: return .orange
        case .activity: return .green
        case .nature: return .mint
        case .culture: return .purple
        case .shopping: return .pink
        case .nightlife: return .indigo
        case .wellness: return .cyan
        }
    }
    
    private var priceColor: Color {
        guard let priceRange = recommendation.priceRange else { return .secondary }
        
        switch priceRange {
        case .free: return .green
        case .budget: return .blue
        case .moderate: return .orange
        case .expensive: return .red
        case .luxury: return .purple
        }
    }
}

// Extension to add corner radius to specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    let sampleRecommendation = TravelRecommendation(
        title: "Sagrada Família",
        location: "Barcelona",
        description: "Visita la obra maestra de Gaudí, una basílica única en el mundo con arquitectura impresionante",
        category: .monument,
        estimatedDuration: "2-3 horas",
        priceRange: .moderate,
        tags: ["Gaudí", "Arquitectura", "Religión", "UNESCO"],
        rating: 4.8
    )
    
    VStack {
        RecommendationCard(recommendation: sampleRecommendation)
        Spacer()
    }
    .padding()
    .background(Color(.systemGray6))
}