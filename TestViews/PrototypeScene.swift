//
//  PrototypeScene.swift
//  TestViews
//
//  Clases para manejar la escena prototipo con estrellas y objetos flotantes
//

import SwiftUI
import QuartzCore

// MARK: - Star Management

/// Gestor de estrellas con optimizaciones de performance
final class StarManager: ObservableObject, Cleanupable {
    @Published private(set) var stars: [Star] = []
    @Published private(set) var isGenerating = false

    private let baseStarDensity = StarConfiguration.baseDensity
    private let starCountMultiplier = StarConfiguration.countMultiplier
    private let minimumStarCount = StarConfiguration.minimumCount
    private let maximumStarCount = StarConfiguration.maximumCount
    private let maxGenerationAttempts = StarConfiguration.maxGenerationAttempts

    private var currentSize: CGSize = .zero
    private var generationTask: Task<Void, Never>?

    func cleanup() {
        generationTask?.cancel()
        generationTask = nil
        stars.removeAll()
    }

    /// Regenera las estrellas si es necesario para el nuevo tamaño
    /// - Parameters:
    ///   - size: Tamaño del contenedor donde se generarán las estrellas
    ///   - baseSize: Tamaño base de cada estrella
    ///   - minDistance: Distancia mínima entre estrellas para evitar solapamiento
    ///   - force: Si es true, regenera las estrellas incluso si el tamaño no ha cambiado
    func regenerateStarsIfNeeded(for size: CGSize, baseSize: CGFloat, minDistance: CGFloat, force: Bool = false) {
        guard size.width > 0, size.height > 0 else {
            stars = []
            currentSize = size
            return
        }

        if !force && size == currentSize && !stars.isEmpty {
            return
        }

        currentSize = size

        // Cancelar generación anterior si existe
        generationTask?.cancel()

        generationTask = Task { [weak self] in
            await self?.generateStarsAsync(in: size, baseSize: baseSize, minDistance: minDistance)
        }
    }

    @MainActor
    private func generateStarsAsync(in size: CGSize, baseSize: CGFloat, minDistance: CGFloat) async {
        guard !Task.isCancelled else {
            #if DEBUG
            print("⚠️ Star generation cancelled before starting")
            #endif
            return
        }

        isGenerating = true
        defer { isGenerating = false }

        do {
            let newStars = try await Task.detached {
                guard !Task.isCancelled else {
                    throw CancellationError()
                }
                return await self.generateStarsSynchronously(in: size, baseSize: baseSize, minDistance: minDistance)
            }.value

            guard !Task.isCancelled else {
                #if DEBUG
                print("⚠️ Star generation cancelled after completion")
                #endif
                return
            }

            await MainActor.run {
                self.stars = newStars
                #if DEBUG
                print("✅ Generated \(newStars.count) stars successfully")
                #endif
            }
        } catch {
            #if DEBUG
            print("❌ Error generating stars: \(error.localizedDescription)")
            #endif
            // Mantener las estrellas existentes en caso de error
        }
    }

    /// Genera estrellas de forma síncrona usando procesamiento paralelo
    /// - Parameters:
    ///   - size: Tamaño del contenedor
    ///   - baseSize: Tamaño base de estrella
    ///   - minDistance: Distancia mínima entre estrellas
    /// - Returns: Array de estrellas generadas con posiciones válidas
    private func generateStarsSynchronously(in size: CGSize, baseSize: CGFloat, minDistance: CGFloat) async -> [Star] {
        let targetCount = adjustedStarCount(for: size)

        // Si el área es muy pequeña, solo mostrar una estrella en el centro
        guard size.width > baseSize * 4, size.height > baseSize * 4 else {
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            return [Star(position: center, size: baseSize, duration: 2.0, scale: 0.85, opacity: 0.7)]
        }

        var generatedStars: [Star] = []
        var attempts = 0
        var currentMinDistance = minDistance
        let minDistanceFloor = max(baseSize * StarConfiguration.absoluteMinDistanceMultiplier, 
                                   StarConfiguration.absoluteMinDistancePoints)

        // Usar operación de alto rendimiento para generación masiva
        await withTaskGroup(of: Star?.self) { group in
            while generatedStars.count < targetCount && attempts < maxGenerationAttempts && !Task.isCancelled {
                // Generar múltiples estrellas en paralelo
                for _ in 0..<min(10, targetCount - generatedStars.count) {
                    group.addTask {
                        await self.generateSingleStar(in: size, baseSize: baseSize, currentMinDistance: currentMinDistance, existingStars: generatedStars)
                    }
                }

                // Recopilar resultados
                for await star in group {
                    if let star = star {
                        generatedStars.append(star)
                        if generatedStars.count >= targetCount { break }
                    }
                }

                attempts += 10

                // Reducir distancia mínima si no encontramos suficientes posiciones
                if attempts % PerformanceConfiguration.distanceReductionInterval == 0 && generatedStars.count < targetCount {
                    currentMinDistance = max(currentMinDistance * StarConfiguration.distanceReductionFactor, minDistanceFloor)
                }
            }
        }

        // Si no pudimos generar estrellas suficientes, crear una en el centro como fallback
        if generatedStars.isEmpty {
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            generatedStars.append(
                Star(
                    position: center,
                    size: baseSize,
                    duration: 2.2,
                    scale: 0.85,
                    opacity: 0.7
                )
            )
        }

        return generatedStars
    }

    private func generateSingleStar(in size: CGSize, baseSize: CGFloat, currentMinDistance: CGFloat, existingStars: [Star]) async -> Star? {
        let padding = max(currentMinDistance, baseSize * 2)

        guard size.width > padding * 2 && size.height > padding * 2 else {
            return nil
        }

        let point = CGPoint(
            x: .random(in: padding...(size.width - padding)),
            y: .random(in: padding...(size.height - padding))
        )

        // Verificar que no esté demasiado cerca de estrellas existentes
        let isValid = existingStars.allSatisfy { existing in
            distanceBetween(point, and: existing.position) >= currentMinDistance
        }

        guard isValid else { return nil }

        let sizeVariation = CGFloat.random(in: StarConfiguration.sizeVariationRange)
        let duration = Double.random(in: StarConfiguration.durationRange)
        let scale = CGFloat.random(in: StarConfiguration.scaleRange)
        let opacity = Double.random(in: StarConfiguration.opacityRange)

        return Star(
            position: point,
            size: baseSize * sizeVariation,
            duration: duration,
            scale: scale,
            opacity: opacity
        )
    }

    private func adjustedStarCount(for size: CGSize) -> Int {
        let area = size.width * size.height
        let baseCount = Int((area * baseStarDensity).rounded())
        let clampedBase = max(minimumStarCount, min(maximumStarCount, baseCount))
        let scaledCount = Int(ceil(CGFloat(clampedBase) * starCountMultiplier))
        return max(minimumStarCount, min(maximumStarCount, scaledCount))
    }

    private func distanceBetween(_ p1: CGPoint, and p2: CGPoint) -> CGFloat {
        sqrt(pow(p2.x - p1.x, 2) + pow(p2.y - p1.y, 2))
    }
}

// MARK: - Floating Object Management

/// Gestor de objetos flotantes con animaciones optimizadas
final class FloatingObjectManager: ObservableObject, Cleanupable {
    @Published private(set) var currentObject: FloatingObject?
    @Published var progress: Double = 0
    @Published var swayAngle: Double = 0

    private let floatingTravelDuration = FloatingObjectConfiguration.travelDuration
    private var completionWorkItem: DispatchWorkItem?
    private var containerSize: CGSize = .zero
    private var floatingKindIndex = 0

    func cleanup() {
        completionWorkItem?.cancel()
        completionWorkItem = nil
        currentObject = nil
        progress = 0
        swayAngle = 0
    }

    func ensureFloatingObject(for size: CGSize, force: Bool = false) {
        guard size.width > 0, size.height > 0 else {
            currentObject = nil
            return
        }

        if !force, let currentObject, currentObject.containerSize == size {
            return
        }

        containerSize = size

        // Crear nuevo objeto flotante
        currentObject = FloatingObject(
            type: nextFloatingType(),
            containerSize: size,
            size: floatingSize(for: size),
            startEdge: FloatingEdge.random()
        )

        progress = 0
        swayAngle = 0

        // Cancelar trabajo anterior
        completionWorkItem?.cancel()

        // Iniciar animaciones
        startFloatingAnimation()

        // Programar nuevo ciclo de flotación
        completionWorkItem = DispatchWorkItem { [weak self, size] in
            self?.ensureFloatingObject(for: size, force: true)
        }

        if let workItem = completionWorkItem {
            DispatchQueue.main.asyncAfter(deadline: .now() + floatingTravelDuration, execute: workItem)
        }
    }

    private func startFloatingAnimation() {
        guard currentObject != nil else { return }

        // Animación de progreso lineal
        withAnimation(.linear(duration: floatingTravelDuration).repeatForever(autoreverses: false)) {
            progress = 1
        }

        // Animación de balanceo
        withAnimation(.easeInOut(duration: FloatingObjectConfiguration.swayCycleDuration).repeatForever(autoreverses: true)) {
            swayAngle = FloatingObjectConfiguration.maxSwayAngle
        }
    }

    private func floatingSize(for size: CGSize) -> CGSize {
        let maxDimension = max(size.width, size.height)
        let width = maxDimension * FloatingObjectConfiguration.sizeRatio
        return CGSize(width: width, height: width)
    }

    private func nextFloatingType() -> FloatingObjectType {
        let types = FloatingObjectType.orderedSequence
        let type = types[floatingKindIndex % types.count]
        floatingKindIndex += 1
        return type
    }

    func calculateFloatingPosition() -> CGPoint? {
        guard let object = currentObject else { return nil }

        let inset: CGFloat = object.size.width / 2 + FloatingObjectConfiguration.edgeInset
        let pathLength = max(object.containerSize.width, object.containerSize.height) + inset * 2
        let displacement = CGFloat(progress) * pathLength

        switch object.startEdge {
        case .top:
            let x = inset + displacement
            return CGPoint(x: min(x, object.containerSize.width - inset), y: inset)
        case .bottom:
            let x = object.containerSize.width - inset - displacement
            return CGPoint(x: max(x, inset), y: object.containerSize.height - inset)
        case .leading:
            let y = inset + displacement
            return CGPoint(x: inset, y: min(y, object.containerSize.height - inset))
        case .trailing:
            let y = object.containerSize.height - inset - displacement
            return CGPoint(x: object.containerSize.width - inset, y: max(y, inset))
        }
    }
}

// MARK: - Scene Lifecycle Management

/// Gestor del ciclo de vida de la escena prototipo
final class PrototypeSceneManager: ObservableObject, Cleanupable {
    @Published private(set) var sceneOpacity: Double = 0
    @Published private(set) var sceneHasEnded: Bool = false

    private let sceneFadeDuration = SceneConfiguration.fadeDuration
    private let sceneVisibleDuration = SceneConfiguration.visibleDuration
    private var fadeOutWorkItem: DispatchWorkItem?

    func cleanup() {
        fadeOutWorkItem?.cancel()
        fadeOutWorkItem = nil
        sceneHasEnded = true
        sceneOpacity = 0
    }

    func startSceneLifecycle() {
        guard sceneOpacity == 0 else { return }

        sceneHasEnded = false
        sceneOpacity = 0

        // Animación de aparición
        withAnimation(.easeInOut(duration: sceneFadeDuration)) {
            sceneOpacity = 1
        }

        // Programar desaparición
        let fadeOutWorkItem = DispatchWorkItem { [weak self] in
            self?.fadeOutWorkItem = nil

            withAnimation(.easeInOut(duration: self?.sceneFadeDuration ?? 2)) {
                self?.sceneOpacity = 0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + (self?.sceneFadeDuration ?? 2)) {
                self?.sceneHasEnded = true
            }
        }

        self.fadeOutWorkItem?.cancel()
        self.fadeOutWorkItem = fadeOutWorkItem

        DispatchQueue.main.asyncAfter(deadline: .now() + sceneVisibleDuration, execute: fadeOutWorkItem)
    }
}

// MARK: - Supporting Types

struct Star: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let duration: Double
    let scale: CGFloat
    let opacity: Double
}

struct FloatingObject {
    let type: FloatingObjectType
    let containerSize: CGSize
    let size: CGSize
    let startEdge: FloatingEdge
}

enum FloatingObjectType {
    case symbol(String)
    case shape(AnyShape)
    case image(String)

    static let orderedSequence: [FloatingObjectType] = {
        let symbols = ["sparkle", "moon.stars.fill", "cloud.moon.rain.fill"].map { FloatingObjectType.symbol($0) }
        let shapes = [AnyShape(Circle()), AnyShape(RoundedRectangle(cornerRadius: 12)), AnyShape(Capsule())].map { FloatingObjectType.shape($0) }
        let images = [FloatingObjectType.image("cat1")]
        return symbols + shapes + images
    }()
}

enum FloatingEdge: CaseIterable {
    case top, bottom, leading, trailing

    static func random() -> FloatingEdge {
        allCases.randomElement() ?? .top
    }
}

struct AnyShape: Shape {
    private let _path: (CGRect) -> Path

    init<S: Shape>(_ shape: S) {
        _path = { rect in
            shape.path(in: rect)
        }
    }

    func path(in rect: CGRect) -> Path {
        _path(rect)
    }
}
