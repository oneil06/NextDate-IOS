//
//  AnimationHelpers.swift
//  NextDate
//
//  Reusable animation helpers for modern micro-interactions
//

import SwiftUI

// MARK: - Animation Constants

struct AppAnimations {
    static let quick: Double = 0.15
    static let standard: Double = 0.25
    static let screenTransition: Double = 0.35
    static let cascadeDelay: Double = 0.03
    static let cascadeDelaySmall: Double = 0.02
    
    static let spring = Animation.spring(response: 0.35, dampingFraction: 0.7)
    static let springBouncy = Animation.spring(response: 0.3, dampingFraction: 0.6)
    static let easeOut = Animation.easeOut(duration: standard)
    static let easeInOut = Animation.easeInOut(duration: standard)
}

// MARK: - Appear Once Modifier

struct AppearOnceModifier: ViewModifier {
    @State private var appeared = false
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 10)
            .onAppear {
                withAnimation(Animation.easeOut(duration: AppAnimations.screenTransition).delay(delay)) {
                    appeared = true
                }
            }
    }
}

extension View {
    func appearOnce(delay: Double = 0) -> some View {
        modifier(AppearOnceModifier(delay: delay))
    }
}

// MARK: - Cascading Animation Modifier

struct CascadingModifier: ViewModifier {
    let index: Int
    @State private var appeared = false
    
    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(x: appeared ? 0 : 50)
            .onAppear {
                withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.6).delay(Double(index) * AppAnimations.cascadeDelay)) {
                    appeared = true
                }
            }
    }
}

extension View {
    func cascade(index: Int) -> some View {
        modifier(CascadingModifier(index: index))
    }
}

// MARK: - Pressable Card Style

struct PressableCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressableCardStyle {
    static var pressable: PressableCardStyle { PressableCardStyle() }
}

// MARK: - Haptic Manager

struct HapticManager {
    static func light() {
        #if canImport(UIKit)
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        #endif
    }
    
    static func medium() {
        #if canImport(UIKit)
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        #endif
    }
    
    static func selection() {
        #if canImport(UIKit)
        let selection = UISelectionFeedbackGenerator()
        selection.selectionChanged()
        #endif
    }
}

// MARK: - Reduce Motion Aware Animation

extension Animation {
    static func reducedMotionIfEnabled(_ animation: Animation) -> Animation {
        #if canImport(UIKit)
        if UIAccessibility.isReduceMotionEnabled {
            return .easeInOut(duration: 0.3)
        }
        #endif
        return animation
    }
}

// MARK: - Bounce Scale Modifier

struct BounceScaleModifier: ViewModifier {
    @State private var isPressed = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = pressing
                }
            }, perform: {})
    }
}

extension View {
    func bounceOnPress() -> some View {
        modifier(BounceScaleModifier())
    }
}

// MARK: - Number Change Animation

struct NumberChangeModifier: ViewModifier {
    let value: Int
    @State private var displayedValue: Int = 0
    
    func body(content: Content) -> some View {
        content
            .opacity(displayedValue == value ? 1 : 0.8)
            .scaleEffect(displayedValue == value ? 1 : 0.98)
            .onChange(of: value) { _, newValue in
                withAnimation(AppAnimations.spring) {
                    displayedValue = newValue
                }
            }
            .onAppear {
                displayedValue = value
            }
    }
}

extension View {
    func animateNumberChange(for value: Int) -> some View {
        modifier(NumberChangeModifier(value: value))
    }
}

// MARK: - Ring Wiggle Modifier

struct RingWiggleModifier: ViewModifier {
    let isActive: Bool
    @State private var rotation: Double = 0
    
    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(rotation))
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        rotation = 6
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            rotation = -6
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            rotation = 0
                        }
                    }
                }
            }
    }
}

extension View {
    func ringWiggle(isActive: Bool) -> some View {
        modifier(RingWiggleModifier(isActive: isActive))
    }
}

// MARK: - Sheet Transition Modifier

struct SheetTransitionModifier: ViewModifier {
    @State private var appeared = false
    
    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .onAppear {
                withAnimation(Animation.easeOut(duration: 0.3)) {
                    appeared = true
                }
            }
    }
}

extension View {
    func sheetTransition() -> some View {
        modifier(SheetTransitionModifier())
    }
}

// MARK: - Progress Bar Animation

struct AnimatedProgressModifier: ViewModifier {
    let value: Double
    @State private var animatedValue: Double = 0
    
    func body(content: Content) -> some View {
        content
            .onChange(of: value) { _, newValue in
                withAnimation(AppAnimations.easeInOut) {
                    animatedValue = newValue
                }
            }
            .onAppear {
                withAnimation(AppAnimations.easeInOut.delay(0.3)) {
                    animatedValue = value
                }
            }
    }
}

extension View {
    func animateProgress(to value: Double) -> some View {
        modifier(AnimatedProgressModifier(value: value))
    }
}

// MARK: - Shimmer Effect

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    let isActive: Bool
    
    func body(content: Content) -> some View {
        if isActive {
            content
                .overlay(
                    GeometryReader { geometry in
                        LinearGradient(
                            colors: [
                                .clear,
                                .white.opacity(0.5),
                                .clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 2)
                        .offset(x: -geometry.size.width + (geometry.size.width * 2 * phase))
                    }
                )
                .mask(content)
                .onAppear {
                    withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                        phase = 1
                    }
                }
        } else {
            content
        }
    }
}

extension View {
    func shimmer(isActive: Bool) -> some View {
        modifier(ShimmerModifier(isActive: isActive))
    }
}

// MARK: - Pulse Animation

struct PulseModifier: ViewModifier {
    let isActive: Bool
    @State private var scale: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                        scale = 1.05
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        scale = 1.0
                    }
                }
            }
    }
}

extension View {
    func pulse(when isActive: Bool) -> some View {
        modifier(PulseModifier(isActive: isActive))
    }
}

// MARK: - Slide In From Bottom

struct SlideInBottomModifier: ViewModifier {
    @State private var offset: CGFloat = 50
    @State private var opacity: Double = 0
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(AppAnimations.easeOut) {
                    offset = 0
                    opacity = 1
                }
            }
    }
}

extension View {
    func slideInFromBottom(delay: Double = 0) -> some View {
        modifier(SlideInBottomModifier(delay: delay))
    }
}

// MARK: - Slide In From Trailing (Right)

struct SlideInFromTrailingModifier: ViewModifier {
    @State private var offset: CGFloat = 50
    @State private var opacity: Double = 0
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .offset(x: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.6).delay(delay)) {
                    offset = 0
                    opacity = 1
                }
            }
    }
}

extension View {
    func slideInFromTrailing(delay: Double = 0) -> some View {
        modifier(SlideInFromTrailingModifier(delay: delay))
    }
}
