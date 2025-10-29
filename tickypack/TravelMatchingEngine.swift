//
//  TravelMatchingEngine.swift
//  tickypack
//
//  Created by LURLAB on 21/10/25.
//

import Foundation
import CoreLocation
import Combine

// MARK: - Travel Matching Engine

class TravelMatchingEngine: ObservableObject {
    static let shared = TravelMatchingEngine()
    
    @Published var isProcessingMatches = false
    @Published var availableMatches: [TravelMatch] = []
    @Published var nearbyTravelers: [UserSocialProfile] = []
    
    private let dataStore = DataStore.shared
    
    private init() {}
    
    // MARK: - Main Matching Functions
    
    /// Find potential travel buddies for a specific trip
    func findTravelBuddies(for trip: Trip, userProfile: UserSocialProfile) async -> [TravelMatch] {
        isProcessingMatches = true
        
        defer {
            DispatchQueue.main.async {
                self.isProcessingMatches = false
            }
        }
        
        // Get all potential users (excluding self and blocked users)
        let allProfiles = await getAllEligibleProfiles(excluding: userProfile.userId)
        
        var matches: [TravelMatch] = []
        
        for candidateProfile in allProfiles {
            // Get candidate's trips that overlap with our trip
            let candidateTrips = getCandidateTrips(for: candidateProfile.userId, overlapping: trip)
            
            for candidateTrip in candidateTrips {
                let compatibility = calculateCompatibility(
                    user1: userProfile,
                    user2: candidateProfile,
                    trip1: trip,
                    trip2: candidateTrip
                )
                
                // Only include matches with compatibility > 40%
                if compatibility.totalScore >= 40.0 {
                    let match = TravelMatch(
                        userId1: userProfile.userId,
                        userId2: candidateProfile.userId,
                        tripId1: trip.id.uuidString,
                        tripId2: candidateTrip.id.uuidString,
                        scoreBreakdown: compatibility,
                        sharedDestination: trip.destination,
                        dateOverlap: calculateDateOverlap(trip1: trip, trip2: candidateTrip),
                        distanceKm: nil
                    )
                    matches.append(match)
                }
            }
        }
        
        // Sort by compatibility score (highest first)
        matches.sort { $0.compatibilityScore > $1.compatibilityScore }
        
        await MainActor.run {
            self.availableMatches = Array(matches.prefix(20)) // Limit to top 20 matches
        }
        
        return matches
    }
    
    /// Find travelers currently in the same destination
    func findNearbyTravelers(userProfile: UserSocialProfile, currentLocation: CLLocation?) async -> [UserSocialProfile] {
        // This would use real-time location data
        // For demo purposes, return sample data
        
        let sampleNearbyTravelers: [UserSocialProfile] = [] // Would be populated with actual nearby users
        
        await MainActor.run {
            self.nearbyTravelers = sampleNearbyTravelers
        }
        
        return sampleNearbyTravelers
    }
    
    /// Get personalized recommendations based on user history and preferences
    func getPersonalizedRecommendations(for userProfile: UserSocialProfile) async -> [UserSocialProfile] {
        let allProfiles = await getAllEligibleProfiles(excluding: userProfile.userId)
        
        return allProfiles.filter { candidate in
            // Filter based on user preferences
            hasCompatiblePreferences(user1: userProfile, user2: candidate)
        }
        .sorted { profile1, profile2 in
            // Sort by trust score and activity
            (profile1.trustScore + Double(profile1.connectionsCount)) >
            (profile2.trustScore + Double(profile2.connectionsCount))
        }
        .prefix(10)
        .map { $0 }
    }
    
    // MARK: - Compatibility Calculation
    
    func calculateCompatibility(
        user1: UserSocialProfile,
        user2: UserSocialProfile,
        trip1: Trip,
        trip2: Trip
    ) -> CompatibilityBreakdown {
        
        var breakdown = CompatibilityBreakdown()
        
        // 1. Destination Match (0-40 points)
        breakdown.destinationMatch = calculateDestinationMatch(trip1: trip1, trip2: trip2)
        
        // 2. Date Overlap (0-25 points)
        breakdown.dateOverlap = calculateDateCompatibility(trip1: trip1, trip2: trip2)
        
        // 3. Travel Style Compatibility (0-15 points)
        breakdown.travelStyle = calculateTravelStyleCompatibility(user1: user1, user2: user2)
        
        // 4. Age Compatibility (0-10 points)
        breakdown.ageCompatibility = calculateAgeCompatibility(user1: user1, user2: user2)
        
        // 5. Language Match (0-5 points)
        breakdown.languageMatch = calculateLanguageCompatibility(user1: user1, user2: user2)
        
        // 6. Interest Overlap (0-5 points)
        breakdown.interestOverlap = calculateInterestCompatibility(user1: user1, user2: user2)
        
        return breakdown
    }
    
    private func calculateDestinationMatch(trip1: Trip, trip2: Trip) -> Double {
        let destination1 = trip1.destination.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let destination2 = trip2.destination.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        if destination1 == destination2 {
            return 40.0 // Exact match
        }
        
        // Check if destinations are in the same country/region
        let commonCountries = getCommonCountries(destination1, destination2)
        if !commonCountries.isEmpty {
            return 25.0 // Same country
        }
        
        // Check if destinations are nearby (same continent, etc.)
        if areDestinationsNearby(destination1, destination2) {
            return 15.0 // Nearby destinations
        }
        
        return 0.0 // No match
    }
    
    private func calculateDateCompatibility(trip1: Trip, trip2: Trip) -> Double {
        let overlap = calculateDateOverlap(trip1: trip1, trip2: trip2)
        
        if overlap <= 0 {
            return 0.0 // No overlap
        } else if overlap >= 7 {
            return 25.0 // Full week overlap or more
        } else if overlap >= 3 {
            return 20.0 // Good overlap
        } else if overlap >= 1 {
            return 15.0 // Some overlap
        }
        
        return 0.0
    }
    
    private func calculateTravelStyleCompatibility(user1: UserSocialProfile, user2: UserSocialProfile) -> Double {
        if user1.travelStyle == user2.travelStyle {
            return 15.0 // Perfect match
        }
        
        // Define compatible travel styles
        let compatiblePairs: [Set<TravelStyle>] = [
            [.soloExplorer, .groupAdventurer],
            [.budgetBackpacker, .culturalImmersion],
            [.luxurySeeker, .relaxationFocused],
            [.adventureSports, .groupAdventurer],
            [.businessTraveler, .luxurySeeker]
        ]
        
        for pair in compatiblePairs {
            if pair.contains(user1.travelStyle) && pair.contains(user2.travelStyle) {
                return 10.0 // Compatible styles
            }
        }
        
        return 5.0 // Neutral compatibility
    }
    
    private func calculateAgeCompatibility(user1: UserSocialProfile, user2: UserSocialProfile) -> Double {
        let ageDifference = abs(user1.age - user2.age)
        
        switch ageDifference {
        case 0...2: return 10.0 // Very close age
        case 3...5: return 8.0  // Close age
        case 6...10: return 6.0 // Acceptable age difference
        case 11...15: return 4.0 // Some age difference
        default: return 2.0 // Large age difference
        }
    }
    
    private func calculateLanguageCompatibility(user1: UserSocialProfile, user2: UserSocialProfile) -> Double {
        let commonLanguages = Set(user1.languages).intersection(Set(user2.languages))
        
        if commonLanguages.isEmpty {
            return 0.0 // No common languages
        } else if commonLanguages.count >= 2 {
            return 5.0 // Multiple common languages
        } else {
            return 3.0 // One common language
        }
    }
    
    private func calculateInterestCompatibility(user1: UserSocialProfile, user2: UserSocialProfile) -> Double {
        let commonInterests = user1.travelInterests.intersection(user2.travelInterests)
        
        let overlapPercentage = Double(commonInterests.count) / Double(max(user1.travelInterests.count, user2.travelInterests.count))
        
        return overlapPercentage * 5.0 // Scale to 0-5 points
    }
    
    // MARK: - Helper Functions
    
    private func calculateDateOverlap(trip1: Trip, trip2: Trip) -> Int {
        let startDate1 = trip1.startDate
        let endDate1 = trip1.endDate
        let startDate2 = trip2.startDate
        let endDate2 = trip2.endDate
        
        let latestStart = max(startDate1, startDate2)
        let earliestEnd = min(endDate1, endDate2)
        
        if latestStart <= earliestEnd {
            return Calendar.current.dateComponents([.day], from: latestStart, to: earliestEnd).day ?? 0
        }
        
        return 0 // No overlap
    }
    
    private func getAllEligibleProfiles(excluding userId: String) async -> [UserSocialProfile] {
        // This would fetch from a real backend/database
        // For demo purposes, return sample profiles
        return generateSampleProfiles().filter { $0.userId != userId }
    }
    
    private func getCandidateTrips(for userId: String, overlapping trip: Trip) -> [Trip] {
        // This would fetch user's trips from backend
        // For demo purposes, return sample trips
        return dataStore.trips.filter { candidateTrip in
            candidateTrip.destination.lowercased() == trip.destination.lowercased() &&
            calculateDateOverlap(trip1: trip, trip2: candidateTrip) > 0
        }
    }
    
    private func hasCompatiblePreferences(user1: UserSocialProfile, user2: UserSocialProfile) -> Bool {
        // Check basic compatibility filters
        let ageDifference = abs(user1.age - user2.age)
        let hasCommonLanguages = !Set(user1.languages).intersection(Set(user2.languages)).isEmpty
        let budgetCompatible = areBudgetsCompatible(user1.budgetPreference, user2.budgetPreference)
        
        return ageDifference <= 15 && (hasCommonLanguages || budgetCompatible)
    }
    
    private func areBudgetsCompatible(_ budget1: SocialBudgetRange, _ budget2: SocialBudgetRange) -> Bool {
        let budgetOrder: [SocialBudgetRange] = [.ultraBudget, .budget, .midRange, .upscale, .luxury]
        
        guard let index1 = budgetOrder.firstIndex(of: budget1),
              let index2 = budgetOrder.firstIndex(of: budget2) else {
            return false
        }
        
        return abs(index1 - index2) <= 1 // Adjacent budget ranges are compatible
    }
    
    private func getCommonCountries(_ destination1: String, _ destination2: String) -> Set<String> {
        // This would use a real geographic database
        // For demo purposes, return simple string matching
        let commonWords = Set(destination1.components(separatedBy: " ")).intersection(Set(destination2.components(separatedBy: " ")))
        return commonWords
    }
    
    private func areDestinationsNearby(_ destination1: String, _ destination2: String) -> Bool {
        // This would use real geographic data and distances
        // For demo purposes, return simple heuristic
        let europeanCities = ["madrid", "barcelona", "paris", "rome", "london", "berlin", "amsterdam"]
        let isDestination1European = europeanCities.contains { destination1.contains($0) }
        let isDestination2European = europeanCities.contains { destination2.contains($0) }
        
        return isDestination1European && isDestination2European
    }
    
    // MARK: - Sample Data Generation
    
    private func generateSampleProfiles() -> [UserSocialProfile] {
        return [
            UserSocialProfile(
                userId: "user_001",
                displayName: "María González",
                bio: "Amante de la fotografía y la cultura local. Siempre buscando experiencias auténticas.",
                dateOfBirth: Calendar.current.date(byAdding: .year, value: -28, to: Date()) ?? Date(),
                profileImageURL: nil,
                languages: ["es", "en"],
                travelStyle: .culturalImmersion,
                travelInterests: [.photography, .museums, .food, .history],
                budgetPreference: .midRange,
                groupSizePreference: .smallGroup,
                accommodationPreference: .bnb,
                privacySettings: PrivacySettings(),
                verifications: [.email, .phone],
                trustScore: 4.6,
                totalReviews: 12,
                averageRating: 4.6,
                connectionsCount: 34,
                tripsCompletedWithBuddies: 8,
                countriesVisited: ["ES", "FR", "IT", "PT", "MA"],
                badges: [.explorer, .connector]
            ),
            UserSocialProfile(
                userId: "user_002",
                displayName: "Alex Thompson",
                bio: "Adventure seeker and hiking enthusiast. Love exploring off-the-beaten-path destinations.",
                dateOfBirth: Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date(),
                profileImageURL: nil,
                languages: ["en", "fr"],
                travelStyle: .adventureSports,
                travelInterests: [.hiking, .nature, .photography, .sports],
                budgetPreference: .budget,
                groupSizePreference: .smallGroup,
                accommodationPreference: .hostel,
                privacySettings: PrivacySettings(),
                verifications: [.email, .phone, .socialMedia],
                trustScore: 4.3,
                totalReviews: 8,
                averageRating: 4.3,
                connectionsCount: 22,
                tripsCompletedWithBuddies: 6,
                countriesVisited: ["FR", "CH", "AT", "NO", "IS"],
                badges: [.explorer]
            ),
            UserSocialProfile(
                userId: "user_003",
                displayName: "Sofia Rossi",
                bio: "Luxury travel lover with a passion for art and fine dining. Let's explore in style!",
                dateOfBirth: Calendar.current.date(byAdding: .year, value: -32, to: Date()) ?? Date(),
                profileImageURL: nil,
                languages: ["it", "en", "es"],
                travelStyle: .luxurySeeker,
                travelInterests: [.art, .food, .shopping, .architecture],
                budgetPreference: .luxury,
                groupSizePreference: .couple,
                accommodationPreference: .luxury,
                privacySettings: PrivacySettings(),
                verifications: [.email, .phone, .governmentId],
                trustScore: 4.9,
                totalReviews: 25,
                averageRating: 4.9,
                connectionsCount: 67,
                tripsCompletedWithBuddies: 15,
                countriesVisited: ["IT", "FR", "ES", "US", "JP", "AU"],
                badges: [.explorer, .fiveStars, .trusted]
            )
        ]
    }
}

// MARK: - Matching Filter System

struct TravelMatchingFilters {
    var destinations: Set<String> = []
    var dateRange: DateInterval?
    var ageRange: ClosedRange<Int> = 18...65
    var budgetRanges: Set<SocialBudgetRange> = Set(SocialBudgetRange.allCases)
    var travelStyles: Set<TravelStyle> = Set(TravelStyle.allCases)
    var verificationRequired: Set<VerificationType> = []
    var minTrustScore: Double = 0.0
    var maxDistanceKm: Double? = nil
    var languages: Set<String> = []
    var interests: Set<TravelInterest> = []
    
    func matches(_ profile: UserSocialProfile, _ trip: Trip) -> Bool {
        // Apply all filters
        if !destinations.isEmpty && !destinations.contains(trip.destination) {
            return false
        }
        
        if let dateRange = dateRange {
            let tripInterval = DateInterval(start: trip.startDate, end: trip.endDate)
            if !dateRange.intersects(tripInterval) {
                return false
            }
        }
        
        if !ageRange.contains(profile.age) {
            return false
        }
        
        if !budgetRanges.contains(profile.budgetPreference) {
            return false
        }
        
        if !travelStyles.contains(profile.travelStyle) {
            return false
        }
        
        if !verificationRequired.isEmpty && verificationRequired.intersection(profile.verifications).isEmpty {
            return false
        }
        
        if profile.trustScore < minTrustScore {
            return false
        }
        
        if !languages.isEmpty && Set(profile.languages).intersection(languages).isEmpty {
            return false
        }
        
        if !interests.isEmpty && profile.travelInterests.intersection(interests).isEmpty {
            return false
        }
        
        return true
    }
}

// MARK: - Real-time Matching Notifications

struct MatchingNotification {
    let type: NotificationType
    let title: String
    let message: String
    let userId: String?
    let tripId: String?
    let timestamp: Date = Date()
    
    enum NotificationType {
        case newMatch
        case nearbyTraveler
        case connectionRequest
        case tripUpdate
        case groupInvite
    }
}

extension TravelMatchingEngine {
    
    func subscribeToRealTimeMatches(for userId: String) {
        // This would set up WebSocket or similar real-time connection
        // to notify users of new matches as they become available
        print("Subscribed to real-time matches for user: \(userId)")
    }
    
    func unsubscribeFromRealTimeMatches(for userId: String) {
        // Clean up real-time subscriptions
        print("Unsubscribed from real-time matches for user: \(userId)")
    }
    
    private func sendMatchingNotification(_ notification: MatchingNotification) {
        // This would send push notification through APNS
        print("Sending notification: \(notification.title)")
    }
}