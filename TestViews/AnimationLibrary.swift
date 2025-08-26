//
//  AnimationLibrary.swift
//  TestViews
//
//  Created by Daniel Jesus Callisaya Hidalgo on 24/8/25.
//

import SwiftUI

// MARK: - Animation Library

/// A reusable library of SwiftUI animations and effects
struct AnimationLibrary {
    
    // MARK: - Classic Animations
    
    /// Pulsing scale animation view
    struct PulsingScaleView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        @State private var isAnimating = false
        
        init(iconName: String = "star.fill", color: Color = .yellow, iconSize: CGFloat = 64) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .scaleEffect(isAnimating ? 1.5 : 1.0)
                .accessibilityLabel("Icono con animación de escala")
                .onAppear {
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        isAnimating = true
                    }
                }
                .onDisappear {
                    isAnimating = false
                }
        }
    }
    
    /// Continuous rotation animation view
    struct RotatingView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        let duration: Double
        @State private var isAnimating = false
        
        init(iconName: String = "arrow.2.circlepath", color: Color = .blue, iconSize: CGFloat = 64, duration: Double = 2.0) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
            self.duration = duration
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .accessibilityLabel("Icono rotatorio")
                .onAppear {
                    withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                        isAnimating = true
                    }
                }
                .onDisappear {
                    isAnimating = false
                }
        }
    }
    
    /// Opacity fade animation view
    struct OpacityFadeView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        let duration: Double
        @State private var isAnimating = false
        
        init(iconName: String = "star.fill", color: Color = .green, iconSize: CGFloat = 64, duration: Double = 0.8) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
            self.duration = duration
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .opacity(isAnimating ? 0.2 : 1.0)
                .accessibilityLabel("Icono con animación de opacidad")
                .onAppear {
                    withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                        isAnimating = true
                    }
                }
                .onDisappear {
                    isAnimating = false
                }
        }
    }
    
    /// Interactive spring scale animation view
    struct SpringScaleView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        let maxScale: CGFloat
        @State private var currentScale: CGFloat = 1.0
        
        init(iconName: String = "star.fill", color: Color = .purple, iconSize: CGFloat = 64, maxScale: CGFloat = 1.8) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
            self.maxScale = maxScale
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .scaleEffect(currentScale)
                .accessibilityLabel("Icono interactivo")
                .accessibilityHint("Toca para ver animación con resorte")
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                        currentScale = currentScale == 1.0 ? maxScale : 1.0
                    }
                }
        }
    }
    
    // MARK: - Symbol Effects (iOS 17+)
    
    /// Pulse symbol effect
    @available(iOS 17.0, *)
    struct PulseSymbolView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        let triggerInterval: Double
        @State private var trigger = false
        @State private var timer: Timer?
        
        init(iconName: String, color: Color, iconSize: CGFloat = 64, triggerInterval: Double = 2.0) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
            self.triggerInterval = triggerInterval
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .symbolEffect(.pulse, options: .speed(0.7), value: trigger)
                .accessibilityLabel("Icono con efecto pulse")
                .onAppear {
                    startTimer()
                }
                .onDisappear {
                    stopTimer()
                }
        }
        
        private func startTimer() {
            timer = Timer.scheduledTimer(withTimeInterval: triggerInterval, repeats: true) { _ in
                trigger.toggle()
            }
        }
        
        private func stopTimer() {
            timer?.invalidate()
            timer = nil
        }
    }
    
    /// Bounce symbol effect
    @available(iOS 17.0, *)
    struct BounceSymbolView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        let triggerInterval: Double
        @State private var trigger = false
        @State private var timer: Timer?
        
        init(iconName: String, color: Color, iconSize: CGFloat = 64, triggerInterval: Double = 2.0) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
            self.triggerInterval = triggerInterval
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .symbolEffect(.bounce, options: .speed(0.7), value: trigger)
                .accessibilityLabel("Icono con efecto bounce")
                .onAppear {
                    startTimer()
                }
                .onDisappear {
                    stopTimer()
                }
        }
        
        private func startTimer() {
            timer = Timer.scheduledTimer(withTimeInterval: triggerInterval, repeats: true) { _ in
                trigger.toggle()
            }
        }
        
        private func stopTimer() {
            timer?.invalidate()
            timer = nil
        }
    }
    
    /// Variable color symbol effect
    @available(iOS 17.0, *)
    struct VariableColorView: View {
        let iconName: String
        let color: Color
        let iconSize: CGFloat
        
        init(iconName: String = "wifi", color: Color = .indigo, iconSize: CGFloat = 64) {
            self.iconName = iconName
            self.color = color
            self.iconSize = iconSize
        }
        
        var body: some View {
            Image(systemName: iconName)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .symbolEffect(.variableColor.iterative.reversing)
                .accessibilityLabel("Icono con color variable")
        }
    }
    
    /// Appear/Disappear toggle view with bounce effect
    @available(iOS 17.0, *)
    struct AppearDisappearView: View {
        let showIcon: String
        let hideIcon: String
        let showColor: Color
        let hideColor: Color
        let iconSize: CGFloat
        let toggleInterval: Double
        @State private var show = false
        @State private var timer: Timer?
        
        init(showIcon: String = "checkmark.circle.fill", 
             hideIcon: String = "circle.dashed",
             showColor: Color = .green, 
             hideColor: Color = .gray,
             iconSize: CGFloat = 64, 
             toggleInterval: Double = 2.0) {
            self.showIcon = showIcon
            self.hideIcon = hideIcon
            self.showColor = showColor
            self.hideColor = hideColor
            self.iconSize = iconSize
            self.toggleInterval = toggleInterval
        }
        
        var body: some View {
            Image(systemName: show ? showIcon : hideIcon)
                .font(.system(size: iconSize))
                .foregroundStyle(show ? showColor : hideColor.opacity(0.4))
                .symbolEffect(.bounce, options: .speed(0.7), value: show)
                .accessibilityLabel(show ? "Icono visible" : "Icono oculto")
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        show = true
                    }
                    startTimer()
                }
                .onDisappear {
                    stopTimer()
                }
        }
        
        private func startTimer() {
            if timer == nil {
                timer = Timer.scheduledTimer(withTimeInterval: toggleInterval, repeats: true) { _ in
                    show.toggle()
                }
            }
        }
        
        private func stopTimer() {
            timer?.invalidate()
            timer = nil
        }
    }
    
    /// Symbol replace transition view
    @available(iOS 17.0, *)
    struct ReplaceView: View {
        let firstIcon: String
        let secondIcon: String
        let color: Color
        let iconSize: CGFloat
        @State private var useFirst = true
        
        init(firstIcon: String = "star.fill", 
             secondIcon: String = "heart.fill", 
             color: Color = .pink, 
             iconSize: CGFloat = 64) {
            self.firstIcon = firstIcon
            self.secondIcon = secondIcon
            self.color = color
            self.iconSize = iconSize
        }
        
        var body: some View {
            Image(systemName: useFirst ? firstIcon : secondIcon)
                .font(.system(size: iconSize))
                .foregroundStyle(color)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityLabel(useFirst ? "Primer símbolo" : "Segundo símbolo")
                .accessibilityHint("Toca para cambiar símbolo")
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        useFirst.toggle()
                    }
                }
        }
    }
}

// MARK: - Convenience Extensions

extension AnimationLibrary {
    /// Quick pulse scale animation (classic)
    static func pulseScale(icon: String = "star.fill", color: Color = .yellow) -> some View {
        PulsingScaleView(iconName: icon, color: color)
    }
    
    /// Quick rotation animation
    static func rotate(icon: String = "arrow.2.circlepath", color: Color = .blue) -> some View {
        RotatingView(iconName: icon, color: color)
    }
    
    /// Quick fade animation
    static func fade(icon: String = "star.fill", color: Color = .green) -> some View {
        OpacityFadeView(iconName: icon, color: color)
    }
    
    /// Quick spring animation
    static func spring(icon: String = "star.fill", color: Color = .purple) -> some View {
        SpringScaleView(iconName: icon, color: color)
    }
    
    /// Quick pulse symbol effect (iOS 17+)
    @available(iOS 17.0, *)
    static func pulseSymbol(icon: String = "star.fill", color: Color = .orange) -> some View {
        PulseSymbolView(iconName: icon, color: color)
    }
    
    /// Quick bounce symbol effect (iOS 17+)
    @available(iOS 17.0, *)
    static func bounceSymbol(icon: String = "star.fill", color: Color = .cyan) -> some View {
        BounceSymbolView(iconName: icon, color: color)
    }
    
    /// Quick appear/disappear effect (iOS 17+)
    @available(iOS 17.0, *)
    static func appearDisappear() -> some View {
        AppearDisappearView()
    }
}