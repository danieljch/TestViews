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
    
    /// Vista con animación de escala pulsante que crece y decrece continuamente
    /// Soporta SF Symbols, imágenes de assets y formas personalizadas
    struct PulsingScaleView: View {
        private let content: AnyView
        @State private var isAnimating = false
        
        // Initializer for SF Symbols (original functionality)
        init(iconName: String = "star.fill", color: Color = .yellow, iconSize: CGFloat = 64) {
            self.content = AnyView(
                Image(systemName: iconName)
                    .font(.system(size: iconSize))
                    .foregroundStyle(color)
                    .frame(width: iconSize, height: iconSize)
            )
        }
        
        // Initializer for asset images (.png, etc.)
        init(imageName: String, size: CGFloat = 64) {
            // Verificar si la imagen existe, usar placeholder si no
            if UIImage(named: imageName) != nil {
                self.content = AnyView(
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                )
            } else {
                // Placeholder cuando la imagen no existe
                self.content = AnyView(
                    Image(systemName: "photo")
                        .font(.system(size: size * 0.6))
                        .foregroundStyle(.gray)
                        .frame(width: size, height: size)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                        )
                )
                #if DEBUG
                print("⚠️ Image '\(imageName)' not found, using placeholder")
                #endif
            }
        }
        
        // Generic initializer for any Shape
        init<S: Shape>(shape: S, color: Color, width: CGFloat, height: CGFloat? = nil) {
            let frameHeight = height ?? width
            self.content = AnyView(
                shape
                    .fill(color)
                    .frame(width: width, height: frameHeight)
            )
        }
        
        var body: some View {
            content
                .scaleEffect(isAnimating ? 1.5 : 1.0)
                .accessibilityLabel("Contenido con animación de escala")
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
    
    /// Vista con animación de rotación oscilante (balanceo)
    /// Rota suavemente de un ángulo a otro creando un efecto de mecedora
    struct RotatingView: View {
        private let content: AnyView
        let duration: Double
        let angle: Double
        @State private var isAnimating = false
        
        // Initializer for SF Symbols
        init(iconName: String = "arrow.2.circlepath", color: Color = .blue, iconSize: CGFloat = 64, duration: Double = 2.5, angle: Double = 25.0) {
            self.content = AnyView(
                Image(systemName: iconName)
                    .font(.system(size: iconSize))
                    .foregroundStyle(color)
                    .frame(width: iconSize, height: iconSize)
            )
            self.duration = duration
            self.angle = angle
        }
        
        // Initializer for asset images
        init(imageName: String, size: CGFloat = 64, duration: Double = 2.5, angle: Double = 25.0) {
            if UIImage(named: imageName) != nil {
                self.content = AnyView(
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                )
            } else {
                self.content = AnyView(
                    Image(systemName: "photo")
                        .font(.system(size: size * 0.6))
                        .foregroundStyle(.gray)
                        .frame(width: size, height: size)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                        )
                )
                #if DEBUG
                print("⚠️ Image '\(imageName)' not found in RotatingView, using placeholder")
                #endif
            }
            self.duration = duration
            self.angle = angle
        }
        
        // Generic initializer for any Shape
        init<S: Shape>(shape: S, color: Color, width: CGFloat, height: CGFloat? = nil, duration: Double = 2.5, angle: Double = 25.0) {
            let frameHeight = height ?? width
            self.content = AnyView(
                shape
                    .fill(color)
                    .frame(width: width, height: frameHeight)
            )
            self.duration = duration
            self.angle = angle
        }
        
        var body: some View {
            content
                .rotationEffect(.degrees(isAnimating ? angle : -angle))
                .accessibilityLabel("Contenido con balanceo")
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
    
    /// Vista con animación de desvanecimiento de opacidad
    /// Alterna entre opacidad completa y reducida creando efecto de parpadeo
    struct OpacityFadeView: View {
        private let content: AnyView
        let duration: Double
        @State private var isAnimating = false

        // Initializer for SF Symbols
        init(iconName: String = "star.fill", color: Color = .green, iconSize: CGFloat = 64, duration: Double = 0.8) {
            self.content = AnyView(
                Image(systemName: iconName)
                    .font(.system(size: iconSize))
                    .foregroundStyle(color)
                    .frame(width: iconSize, height: iconSize)
            )
            self.duration = duration
        }

        // Initializer for asset images
        init(imageName: String, size: CGFloat = 64, duration: Double = 0.8) {
            if UIImage(named: imageName) != nil {
                self.content = AnyView(
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                )
            } else {
                self.content = AnyView(
                    Image(systemName: "photo")
                        .font(.system(size: size * 0.6))
                        .foregroundStyle(.gray)
                        .frame(width: size, height: size)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                        )
                )
                #if DEBUG
                print("⚠️ Image '\(imageName)' not found in OpacityFadeView, using placeholder")
                #endif
            }
            self.duration = duration
        }
        
        // Generic initializer for any Shape
        init<S: Shape>(shape: S, color: Color, width: CGFloat, height: CGFloat? = nil, duration: Double = 0.8) {
            let frameHeight = height ?? width
            self.content = AnyView(
                shape
                    .fill(color)
                    .frame(width: width, height: frameHeight)
            )
            self.duration = duration
        }
        
        var body: some View {
            content
                .opacity(isAnimating ? 0.2 : 1.0)
                .accessibilityLabel("Contenido con animación de opacidad")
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
    
    /// Vista interactiva con animación de escala con efecto resorte
    /// Responde a gestos de tap con animación física realista
    struct SpringScaleView: View {
        private let content: AnyView
        let maxScale: CGFloat
        @State private var currentScale: CGFloat = 1.0
        
        // Initializer for SF Symbols
        init(iconName: String = "star.fill", color: Color = .purple, iconSize: CGFloat = 64, maxScale: CGFloat = 1.8) {
            self.content = AnyView(
                Image(systemName: iconName)
                    .font(.system(size: iconSize))
                    .foregroundStyle(color)
                    .frame(width: iconSize, height: iconSize)
            )
            self.maxScale = maxScale
        }
        
        // Initializer for asset images
        init(imageName: String, size: CGFloat = 64, maxScale: CGFloat = 1.8) {
            if UIImage(named: imageName) != nil {
                self.content = AnyView(
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                )
            } else {
                self.content = AnyView(
                    Image(systemName: "photo")
                        .font(.system(size: size * 0.6))
                        .foregroundStyle(.gray)
                        .frame(width: size, height: size)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                        )
                )
                #if DEBUG
                print("⚠️ Image '\(imageName)' not found in SpringScaleView, using placeholder")
                #endif
            }
            self.maxScale = maxScale
        }
        
        // Generic initializer for any Shape
        init<S: Shape>(shape: S, color: Color, width: CGFloat, height: CGFloat? = nil, maxScale: CGFloat = 1.8) {
            let frameHeight = height ?? width
            self.content = AnyView(
                shape
                    .fill(color)
                    .frame(width: width, height: frameHeight)
            )
            self.maxScale = maxScale
        }
        
        var body: some View {
            content
                .scaleEffect(currentScale)
                .accessibilityLabel("Contenido interactivo")
                .accessibilityHint("Toca para ver animación con resorte")
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                        currentScale = currentScale == 1.0 ? maxScale : 1.0
                    }
                }
        }
    }
    
    // MARK: - Combined Animations
    
    /// A view that creates a twinkling effect by combining scale and opacity animations.
    struct TwinklingView: View {
        private let content: AnyView
        let duration: Double
        let scale: CGFloat
        let opacity: Double
        @State private var isAnimating = false
        
        // Initializer for SF Symbols
        init(iconName: String, color: Color = .yellow, iconSize: CGFloat = 50, duration: Double = 1.5, scale: CGFloat = 0.85, opacity: Double = 0.8) {
            self.content = AnyView(
                Image(systemName: iconName)
                    .font(.system(size: iconSize))
                    .foregroundStyle(color)
                    .frame(width: iconSize, height: iconSize)
            )
            self.duration = duration
            self.scale = scale
            self.opacity = opacity
        }
        
        var body: some View {
            content
                .scaleEffect(isAnimating ? scale : 1.0)
                .opacity(isAnimating ? opacity : 1.0)
                .onAppear {
                    // Add a random delay to desynchronize animations
                    let delay = Double.random(in: 0...duration)
                    withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true).delay(delay)) {
                        isAnimating = true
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
            // Prevenir múltiples timers
            guard timer == nil else { return }
            
            timer = Timer.scheduledTimer(withTimeInterval: triggerInterval, repeats: true) { [weak self] _ in
                self?.trigger.toggle()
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
            // Prevenir múltiples timers
            guard timer == nil else { return }
            
            timer = Timer.scheduledTimer(withTimeInterval: triggerInterval, repeats: true) { [weak self] _ in
                self?.trigger.toggle()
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
            // Prevenir múltiples timers
            guard timer == nil else { return }
            
            timer = Timer.scheduledTimer(withTimeInterval: toggleInterval, repeats: true) { [weak self] _ in
                self?.show.toggle()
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