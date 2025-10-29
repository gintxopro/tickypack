//
//  SocialAnimations.swift
//  tickypack
//
//  Created by LURLAB on 22/10/25.
//  Animaciones y microinteracciones para OnePack Social
//

import SwiftUI

// MARK: - Confetti Effect (al hacer match)
struct ConfettiView: View {
    let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<50, id: \.self) { index in
                ConfettiPiece(color: colors.randomElement() ?? .blue)
                    .offset(x: randomOffset(), y: animate ? 800 : -100)
                    .rotationEffect(.degrees(animate ? Double.random(in: 0...360) : 0))
                    .opacity(animate ? 0 : 1)
                    .animation(
                        .easeOut(duration: Double.random(in: 1.5...3.0))
                        .delay(Double.random(in: 0...0.5)),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
    
    private func randomOffset() -> CGFloat {
        CGFloat.random(in: -150...150)
    }
}

struct ConfettiPiece: View {
    let color: Color
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 8, height: 8)
    }
}

// MARK: - Match Success Overlay
struct MatchSuccessOverlay: View {
    @Binding var isPresented: Bool
    let userName: String
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        isPresented = false
                    }
                }
            
            VStack(spacing: 24) {
                // Animated heart
                Image(systemName: "heart.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.pink, .red],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(isPresented ? 1.0 : 0.5)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: isPresented)
                
                VStack(spacing: 8) {
                    Text("¡Habéis conectado!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Ahora puedes chatear con \(userName)")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                Button(action: {
                    withAnimation {
                        isPresented = false
                    }
                }) {
                    Text("¡Genial!")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [.pink, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white.opacity(0.1))
                    .background(.ultraThinMaterial)
            )
            .padding(32)
            
            // Confetti
            if isPresented {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - Haptic Feedback Manager
class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
    
    // Specific feedback for social actions
    func greetFeedback() {
        impact(style: .light)
    }
    
    func followFeedback() {
        impact(style: .medium)
    }
    
    func matchFeedback() {
        notification(type: .success)
    }
    
    func messageSentFeedback() {
        impact(style: .light)
    }
}

// MARK: - Shimmer Effect (para loading states)
struct ShimmerEffect: View {
    @State private var phase: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color.white.opacity(0.0), location: 0.0),
                    .init(color: Color.white.opacity(0.3), location: 0.5),
                    .init(color: Color.white.opacity(0.0), location: 1.0)
                ]),
                startPoint: .leading,
                endPoint: .trailing
            )
            .offset(x: phase * geometry.size.width)
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 1
                }
            }
        }
    }
}

// View extension para aplicar shimmer
extension View {
    func shimmer() -> some View {
        self.overlay(ShimmerEffect().mask(self))
    }
}

// MARK: - Bounce Animation Modifier
struct BounceAnimation: ViewModifier {
    @State private var bounce = false
    let trigger: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(bounce ? 1.2 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: bounce)
            .onChange(of: trigger) { _ in
                bounce = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    bounce = false
                }
            }
    }
}

extension View {
    func bounceOnTrigger(_ trigger: Bool) -> some View {
        modifier(BounceAnimation(trigger: trigger))
    }
}

// MARK: - Floating Animation
struct FloatingModifier: ViewModifier {
    @State private var isFloating = false
    
    func body(content: Content) -> some View {
        content
            .offset(y: isFloating ? -10 : 0)
            .animation(
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true),
                value: isFloating
            )
            .onAppear {
                isFloating = true
            }
    }
}

extension View {
    func floating() -> some View {
        modifier(FloatingModifier())
    }
}

// MARK: - Pulse Animation
struct PulseModifier: ViewModifier {
    @State private var isPulsing = false
    let color: Color
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Circle()
                    .stroke(color, lineWidth: 2)
                    .scaleEffect(isPulsing ? 1.5 : 1.0)
                    .opacity(isPulsing ? 0.0 : 1.0)
                    .animation(
                        .easeOut(duration: 1.5)
                        .repeatForever(autoreverses: false),
                        value: isPulsing
                    )
            )
            .onAppear {
                isPulsing = true
            }
    }
}

extension View {
    func pulse(color: Color = .blue) -> some View {
        modifier(PulseModifier(color: color))
    }
}

// MARK: - Slide In Animation
struct SlideInModifier: ViewModifier {
    let delay: Double
    @State private var offset: CGFloat = 100
    @State private var opacity: Double = 0
    
    func body(content: Content) -> some View {
        content
            .offset(x: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(delay)) {
                    offset = 0
                    opacity = 1
                }
            }
    }
}

extension View {
    func slideIn(delay: Double = 0) -> some View {
        modifier(SlideInModifier(delay: delay))
    }
}

// MARK: - Notification Badge
struct NotificationBadge: View {
    let count: Int
    
    var body: some View {
        if count > 0 {
            ZStack {
                Circle()
                    .fill(Color.red)
                    .frame(width: 20, height: 20)
                
                Text("\(min(count, 99))")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
            }
            .pulse(color: .red.opacity(0.5))
        }
    }
}

// MARK: - Loading Skeleton
struct SkeletonView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.white.opacity(0.1))
            .shimmer()
    }
}

// MARK: - Preview Helpers
#Preview("Confetti") {
    ZStack {
        Color.black.ignoresSafeArea()
        ConfettiView()
    }
}

#Preview("Match Success") {
    struct MatchSuccessPreview: View {
        @State private var showMatch = true
        
        var body: some View {
            ZStack {
                Color.blue.ignoresSafeArea()
                
                Button("Show Match") {
                    showMatch = true
                }
            }
            .overlay(
                Group {
                    if showMatch {
                        MatchSuccessOverlay(isPresented: $showMatch, userName: "Ana Torres")
                    }
                }
            )
        }
    }
    
    return MatchSuccessPreview()
}

#Preview("Animations") {
    struct AnimationsPreview: View {
        @State private var trigger = false
        
        var body: some View {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 60, height: 60)
                        .pulse()
                    
                    Circle()
                        .fill(Color.green)
                        .frame(width: 60, height: 60)
                        .floating()
                    
                    Button("Bounce") {
                        trigger.toggle()
                    }
                    .padding()
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .bounceOnTrigger(trigger)
                    
                    HStack {
                        Image(systemName: "bell.fill")
                            .font(.title)
                        .overlay(
                            NotificationBadge(count: 5)
                                .offset(x: 15, y: -15)
                        )
                    }
                    
                    SkeletonView()
                        .frame(height: 60)
                        .padding()
                }
            }
        }
    }
    
    return AnimationsPreview()
}
