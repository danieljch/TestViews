//
//  AnimationProtocols.swift
//  TestViews
//
//  Protocolos y tipos para mejorar la arquitectura de animaciones
//

import SwiftUI

// MARK: - Animation Protocols

/// Protocolo base para todas las animaciones personalizadas
protocol AnimatableView: View {
    associatedtype Content: View
    associatedtype ViewType: View

    /// Tipo de animación que implementa esta vista
    var animationType: AnimationType { get }

    /// Crea la vista con el contenido proporcionado
    @ViewBuilder func createView(with content: Content) -> ViewType
}

/// Tipos de animación disponibles
enum AnimationType {
    case pulse(duration: Double = 1.0, scale: CGFloat = 1.5)
    case rotate(duration: Double = 2.5, angle: Double = 25.0)
    case fade(duration: Double = 0.8, opacity: Double = 0.2)
    case spring(maxScale: CGFloat = 1.8)
    case twinkle(duration: Double = 1.5, scale: CGFloat = 0.85, opacity: Double = 0.8)

    // Efectos de símbolos (iOS 17+)
    case pulseSymbol(interval: Double = 2.0)
    case bounceSymbol(interval: Double = 2.0)
    case variableColor
    case appearDisappear(interval: Double = 2.0)
    case replace

    /// Duración recomendada para este tipo de animación
    var recommendedDuration: Double {
        switch self {
        case .pulse(let duration, _), .rotate(let duration, _), .fade(let duration, _):
            return duration
        case .spring:
            return 0.4 // Spring response time
        case .twinkle(let duration, _, _):
            return duration
        case .pulseSymbol(let interval), .bounceSymbol(let interval):
            return interval
        case .appearDisappear(let interval):
            return interval
        case .replace:
            return 0.35
        case .variableColor:
            return 2.0 // Continuous effect
        }
    }
}

// MARK: - Animation Configuration

/// Configuración global para animaciones
struct AnimationConfiguration {
    let enableAnimations: Bool
    let animationSpeed: Double
    let reduceMotion: Bool

    static let `default` = AnimationConfiguration(
        enableAnimations: true,
        animationSpeed: 1.0,
        reduceMotion: false
    )

    static let reducedMotion = AnimationConfiguration(
        enableAnimations: false,
        animationSpeed: 1.0,
        reduceMotion: true
    )
}

// MARK: - Content Types

/// Tipos de contenido que pueden ser animados
enum AnimationContentType {
    case symbol(String, Color, CGFloat = 64)
    case image(String, CGFloat = 64)
    case shape(AnyShape, Color, CGSize)

    var id: String {
        switch self {
        case .symbol(let name, _, _):
            return "symbol_\(name)"
        case .image(let name, _):
            return "image_\(name)"
        case .shape(_, _, let size):
            return "shape_\(size.width)x\(size.height)"
        }
    }
}

// MARK: - Performance Helpers

/// Clase para manejar operaciones de alto rendimiento en segundo plano
final class AnimationPerformanceManager {
    static let shared = AnimationPerformanceManager()

    private var displayLink: CADisplayLink?
    private var lastFrameTime: CFTimeInterval = 0
    private var frameCallbacks: [(Double) -> Void] = []

    private init() {
        setupDisplayLink()
    }

    private func setupDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(frameUpdate))
        displayLink?.add(to: .main, forMode: .common)
        displayLink?.isPaused = true
    }

    @objc private func frameUpdate() {
        let currentTime = CACurrentMediaTime()
        let deltaTime = currentTime - lastFrameTime
        lastFrameTime = currentTime

        frameCallbacks.forEach { $0(deltaTime) }
    }

    func addFrameCallback(_ callback: @escaping (Double) -> Void) {
        frameCallbacks.append(callback)
        displayLink?.isPaused = false
    }

    func removeFrameCallback(_ callback: @escaping (Double) -> Void) {
        frameCallbacks.removeAll { $0 as AnyObject === callback as AnyObject }
        if frameCallbacks.isEmpty {
            displayLink?.isPaused = true
        }
    }

    deinit {
        displayLink?.invalidate()
    }
}

// MARK: - Memory Management

/// Protocolo para objetos que necesitan limpieza de recursos
protocol Cleanupable {
    func cleanup()
}

// MARK: - Animation State

/// Estados posibles de una animación
enum AnimationState {
    case idle
    case starting
    case running
    case pausing
    case paused
    case stopping
    case stopped
}
