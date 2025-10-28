//
//  AnimationConstants.swift
//  TestViews
//
//  Constantes de configuración para animaciones y escenas
//

import Foundation
import CoreGraphics

// MARK: - Scene Configuration

struct SceneConfiguration {
    /// Duración de la animación de aparición/desaparición de la escena
    static let fadeDuration: Double = 2.0
    
    /// Duración de visibilidad de la escena antes de desvanecerse
    static let visibleDuration: Double = 30.0
}

// MARK: - Star Configuration

struct StarConfiguration {
    /// Densidad base de estrellas por píxel cuadrado
    static let baseDensity: CGFloat = 0.00002
    
    /// Multiplicador para ajustar el conteo de estrellas
    static let countMultiplier: CGFloat = 0.45
    
    /// Número mínimo de estrellas a generar
    static let minimumCount: Int = 3
    
    /// Número máximo de estrellas a generar
    static let maximumCount: Int = 30
    
    /// Intentos máximos para generar estrellas sin solapamiento
    static let maxGenerationAttempts: Int = 4500
    
    /// Factor de tamaño base de estrella relativo a la dimensión de pantalla
    static let sizeRatio: CGFloat = 0.0590625
    
    /// Multiplicador de distancia mínima entre estrellas
    static let minDistanceMultiplier: CGFloat = 2.5
    
    /// Ratio de distancia mínima relativo a la dimensión de pantalla
    static let minDistanceRatio: CGFloat = 0.14
    
    /// Factor de reducción de distancia mínima cuando no se encuentran posiciones
    static let distanceReductionFactor: CGFloat = 0.85
    
    /// Distancia mínima absoluta entre estrellas (floor)
    static let absoluteMinDistanceMultiplier: CGFloat = 1.8
    
    /// Distancia mínima absoluta en puntos
    static let absoluteMinDistancePoints: CGFloat = 24
    
    /// Rango de variación de tamaño de estrellas
    static let sizeVariationRange: ClosedRange<CGFloat> = 0.6...1.35
    
    /// Rango de duración de animación de parpadeo
    static let durationRange: ClosedRange<Double> = 1.6...3.4
    
    /// Rango de escala en animación de parpadeo
    static let scaleRange: ClosedRange<CGFloat> = 0.72...0.94
    
    /// Rango de opacidad en animación de parpadeo
    static let opacityRange: ClosedRange<Double> = 0.35...0.85
}

// MARK: - Floating Object Configuration

struct FloatingObjectConfiguration {
    /// Duración del viaje completo del objeto flotante
    static let travelDuration: Double = 20.0
    
    /// Tamaño del objeto flotante relativo a la dimensión máxima de pantalla
    static let sizeRatio: CGFloat = 0.18
    
    /// Inset desde los bordes de la pantalla
    static let edgeInset: CGFloat = 12
    
    /// Duración del ciclo de balanceo
    static let swayCycleDuration: Double = 3.0
    
    /// Ángulo máximo de balanceo en grados
    static let maxSwayAngle: Double = 8.0
}

// MARK: - Animation Defaults

struct AnimationDefaults {
    /// Tamaño por defecto de íconos
    static let iconSize: CGFloat = 64
    
    /// Duración por defecto de animación de escala pulsante
    static let pulseScaleDuration: Double = 1.0
    
    /// Escala máxima en animación pulsante
    static let pulseMaxScale: CGFloat = 1.5
    
    /// Duración por defecto de animación de rotación
    static let rotationDuration: Double = 2.5
    
    /// Ángulo máximo de rotación
    static let rotationMaxAngle: Double = 25.0
    
    /// Duración por defecto de animación de desvanecimiento
    static let fadeDuration: Double = 0.8
    
    /// Opacidad mínima en desvanecimiento
    static let fadeMinOpacity: Double = 0.2
    
    /// Escala máxima en animación con resorte
    static let springMaxScale: CGFloat = 1.8
    
    /// Tiempo de respuesta del resorte
    static let springResponse: Double = 0.4
    
    /// Factor de amortiguación del resorte
    static let springDamping: Double = 0.5
    
    /// Intervalo de trigger para efectos de símbolos (iOS 17+)
    static let symbolEffectInterval: Double = 2.0
    
    /// Velocidad de efectos de símbolos
    static let symbolEffectSpeed: Double = 0.7
    
    /// Duración de transición de reemplazo de símbolos
    static let symbolReplaceDuration: Double = 0.35
    
    /// Intervalo de toggle para efectos appear/disappear
    static let appearDisappearInterval: Double = 2.0
}

// MARK: - Performance Configuration

struct PerformanceConfiguration {
    /// Número de estrellas a generar en paralelo por lote
    static let parallelStarBatchSize: Int = 10
    
    /// Intervalo de intentos para reducir distancia mínima
    static let distanceReductionInterval: Int = 500
    
    /// Número mínimo de dimensiones para evitar área muy pequeña
    static let minimumAreaMultiplier: CGFloat = 4
}

// MARK: - Visual Configuration

struct VisualConfiguration {
    /// Colores del gradiente de fondo
    static let backgroundGradientColors: [CGFloat] = [
        0.0, 0.0, 0.0,       // Negro
        0.03, 0.05, 0.18,    // Azul oscuro
    ]
    
    /// Opacidad del fondo negro final
    static let backgroundBlackOpacity: Double = 0.85
    
    /// Opacidad de la sombra de objetos flotantes
    static let floatingShadowOpacity: Double = 0.25
    
    /// Radio de la sombra de objetos flotantes
    static let floatingShadowRadius: CGFloat = 12
    
    /// Opacidad de objetos flotantes
    static let floatingObjectOpacity: Double = 0.85
    
    /// Opacidad de formas flotantes
    static let floatingShapeOpacity: Double = 0.6
}


