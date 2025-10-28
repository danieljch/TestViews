//
//  OptimizedPrototypeView.swift
//  TestViews
//
//  Vista prototipo optimizada para máximo rendimiento en movimientos de pantalla
//

import SwiftUI
import QuartzCore

// MARK: - Optimized Scene Manager

/// Gestor de escena optimizado con sistema de tiempo unificado
final class OptimizedSceneManager: ObservableObject {
    @Published private(set) var sceneOpacity: Double = 0
    @Published private(set) var sceneHasEnded: Bool = false
    @Published private(set) var currentTime: Double = 0

    private let sceneFadeDuration = SceneConfiguration.fadeDuration
    private let sceneVisibleDuration = SceneConfiguration.visibleDuration

    private var displayLink: CADisplayLink?
    private var startTime: CFTimeInterval = 0
    private var sceneStartTime: CFTimeInterval = 0
    private var fadeOutWorkItem: DispatchWorkItem?

    init() {
        setupDisplayLink()
    }

    private func setupDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(updateTime))
        displayLink?.add(to: .main, forMode: .common)
        displayLink?.isPaused = true
    }

    @objc private func updateTime() {
        let currentTimeInterval = CACurrentMediaTime()

        if startTime == 0 {
            startTime = currentTimeInterval
        }

        currentTime = currentTimeInterval - startTime

        // Verificar si la escena debe terminar
        if currentTime - sceneStartTime >= sceneVisibleDuration {
            endScene()
        }
    }

    func startScene() {
        sceneHasEnded = false
        sceneOpacity = 0
        sceneStartTime = currentTime

        // Animación de aparición
        withAnimation(.easeInOut(duration: sceneFadeDuration)) {
            sceneOpacity = 1
        }

        displayLink?.isPaused = false

        // Programar finalización
        fadeOutWorkItem?.cancel()
        fadeOutWorkItem = DispatchWorkItem { [weak self] in
            self?.endScene()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + sceneVisibleDuration, execute: fadeOutWorkItem!)
    }

    private func endScene() {
        guard !sceneHasEnded else { return }

        withAnimation(.easeInOut(duration: sceneFadeDuration)) {
            sceneOpacity = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + sceneFadeDuration) {
            self.sceneHasEnded = true
            self.displayLink?.isPaused = true
        }
    }

    func reset() {
        displayLink?.isPaused = true
        startTime = 0
        sceneStartTime = 0
        currentTime = 0
        sceneOpacity = 0
        sceneHasEnded = false
        fadeOutWorkItem?.cancel()
    }

    deinit {
        displayLink?.invalidate()
    }
}

// MARK: - Optimized Star Manager

/// Gestor de estrellas optimizado con generación eficiente
final class OptimizedStarManager: ObservableObject {
    @Published private(set) var stars: [OptimizedStar] = []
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

        generationTask?.cancel()

        generationTask = Task { [weak self] in
            await self?.generateStarsAsync(in: size, baseSize: baseSize, minDistance: minDistance)
        }
    }

    @MainActor
    private func generateStarsAsync(in size: CGSize, baseSize: CGFloat, minDistance: CGFloat) async {
        guard !Task.isCancelled else {
            #if DEBUG
            print("⚠️ Optimized star generation cancelled before starting")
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
                print("⚠️ Optimized star generation cancelled after completion")
                #endif
                return
            }

            await MainActor.run {
                self.stars = newStars
                #if DEBUG
                print("✅ Generated \(newStars.count) optimized stars successfully")
                #endif
            }
        } catch {
            #if DEBUG
            print("❌ Error generating optimized stars: \(error.localizedDescription)")
            #endif
            // Mantener las estrellas existentes en caso de error
        }
    }

    private func generateStarsSynchronously(in size: CGSize, baseSize: CGFloat, minDistance: CGFloat) async -> [OptimizedStar] {
        let targetCount = adjustedStarCount(for: size)

        guard size.width > baseSize * 4, size.height > baseSize * 4 else {
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            return [OptimizedStar(position: center, size: baseSize, duration: 2.0, scale: 0.85, opacity: 0.7)]
        }

        var generatedStars: [OptimizedStar] = []
        var attempts = 0
        var currentMinDistance = minDistance
        let minDistanceFloor = max(baseSize * StarConfiguration.absoluteMinDistanceMultiplier, 
                                   StarConfiguration.absoluteMinDistancePoints)

        // Usar operación de alto rendimiento para generación masiva
        await withTaskGroup(of: OptimizedStar?.self) { group in
            while generatedStars.count < targetCount && attempts < maxGenerationAttempts && !Task.isCancelled {
                for _ in 0..<min(10, targetCount - generatedStars.count) {
                    group.addTask {
                        await self.generateSingleStar(in: size, baseSize: baseSize, currentMinDistance: currentMinDistance, existingStars: generatedStars)
                    }
                }

                for await star in group {
                    if let star = star {
                        generatedStars.append(star)
                        if generatedStars.count >= targetCount { break }
                    }
                }

                attempts += 10

                if attempts % PerformanceConfiguration.distanceReductionInterval == 0 && generatedStars.count < targetCount {
                    currentMinDistance = max(currentMinDistance * StarConfiguration.distanceReductionFactor, minDistanceFloor)
                }
            }
        }

        if generatedStars.isEmpty {
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            generatedStars.append(
                OptimizedStar(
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

    private func generateSingleStar(in size: CGSize, baseSize: CGFloat, currentMinDistance: CGFloat, existingStars: [OptimizedStar]) async -> OptimizedStar? {
        let padding = max(currentMinDistance, baseSize * 2)

        guard size.width > padding * 2 && size.height > padding * 2 else {
            return nil
        }

        let point = CGPoint(
            x: .random(in: padding...(size.width - padding)),
            y: .random(in: padding...(size.height - padding))
        )

        let isValid = existingStars.allSatisfy { existing in
            distanceBetween(point, and: existing.position) >= currentMinDistance
        }

        guard isValid else { return nil }

        let sizeVariation = CGFloat.random(in: StarConfiguration.sizeVariationRange)
        let duration = Double.random(in: StarConfiguration.durationRange)
        let scale = CGFloat.random(in: StarConfiguration.scaleRange)
        let opacity = Double.random(in: StarConfiguration.opacityRange)

        return OptimizedStar(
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

// MARK: - Optimized Floating Object

/// Objeto flotante optimizado con cálculo de posición eficiente
struct OptimizedFloatingObject {
    let type: FloatingObjectType
    let containerSize: CGSize
    let size: CGSize
    let startEdge: FloatingEdge
    let startTime: Double
    let travelDuration = FloatingObjectConfiguration.travelDuration

    /// Calcula la posición actual del objeto flotante basada en el tiempo transcurrido
    /// - Parameter currentTime: Tiempo actual desde el inicio de la escena
    /// - Returns: Posición calculada del objeto en el contenedor
    func calculatePosition(at currentTime: Double) -> CGPoint {
        let elapsed = currentTime - startTime
        let progress = min(elapsed / travelDuration, 1.0)

        let inset: CGFloat = size.width / 2 + FloatingObjectConfiguration.edgeInset
        let pathLength = max(containerSize.width, containerSize.height) + inset * 2
        let displacement = CGFloat(progress) * pathLength

        switch startEdge {
        case .top:
            let x = inset + displacement
            return CGPoint(x: min(x, containerSize.width - inset), y: inset)
        case .bottom:
            let x = containerSize.width - inset - displacement
            return CGPoint(x: max(x, inset), y: containerSize.height - inset)
        case .leading:
            let y = inset + displacement
            return CGPoint(x: inset, y: min(y, containerSize.height - inset))
        case .trailing:
            let y = containerSize.height - inset - displacement
            return CGPoint(x: containerSize.width - inset, y: max(y, inset))
        }
    }

    /// Calcula posición alternativa más eficiente usando interpolación lineal
    func calculatePositionOptimized(at currentTime: Double) -> CGPoint {
        let elapsed = currentTime - startTime
        let progress = min(elapsed / travelDuration, 1.0)

        let startPoint: CGPoint
        let endPoint: CGPoint

        let inset = FloatingObjectConfiguration.edgeInset
        
        switch startEdge {
        case .top:
            startPoint = CGPoint(x: size.width / 2 + inset, y: size.height / 2 + inset)
            endPoint = CGPoint(x: containerSize.width - size.width / 2 - inset, y: size.height / 2 + inset)
        case .bottom:
            startPoint = CGPoint(x: containerSize.width - size.width / 2 - inset, y: containerSize.height - size.height / 2 - inset)
            endPoint = CGPoint(x: size.width / 2 + inset, y: containerSize.height - size.height / 2 - inset)
        case .leading:
            startPoint = CGPoint(x: size.width / 2 + inset, y: size.height / 2 + inset)
            endPoint = CGPoint(x: size.width / 2 + inset, y: containerSize.height - size.height / 2 - inset)
        case .trailing:
            startPoint = CGPoint(x: containerSize.width - size.width / 2 - inset, y: containerSize.height - size.height / 2 - inset)
            endPoint = CGPoint(x: containerSize.width - size.width / 2 - inset, y: size.height / 2 + inset)
        }

        // Interpolación lineal más eficiente
        let x = startPoint.x + (endPoint.x - startPoint.x) * CGFloat(progress)
        let y = startPoint.y + (endPoint.y - startPoint.y) * CGFloat(progress)

        return CGPoint(x: x, y: y)
    }

    /// Calcula el ángulo de balanceo basado en el tiempo usando función sinusoidal
    /// - Parameter currentTime: Tiempo actual desde el inicio de la escena
    /// - Returns: Ángulo de balanceo en grados
    func calculateSwayAngle(at currentTime: Double) -> Double {
        let elapsed = currentTime - startTime
        let swayProgress = elapsed / FloatingObjectConfiguration.swayCycleDuration
        return sin(swayProgress * 2 * .pi) * FloatingObjectConfiguration.maxSwayAngle
    }

    /// Verifica si el objeto ha completado su ciclo
    func isCompleted(at currentTime: Double) -> Bool {
        return currentTime - startTime >= travelDuration
    }
}

// MARK: - Optimized Floating Manager

/// Gestor de objetos flotantes con cálculos optimizados
final class OptimizedFloatingObjectManager: ObservableObject {
    @Published private(set) var currentObject: OptimizedFloatingObject?
    @Published private(set) var swayAngle: Double = 0

    private var containerSize: CGSize = .zero
    private var floatingKindIndex = 0

    func cleanup() {
        currentObject = nil
        swayAngle = 0
    }

    func ensureFloatingObject(for size: CGSize, currentTime: Double, force: Bool = false) {
        guard size.width > 0, size.height > 0 else {
            currentObject = nil
            return
        }

        if !force, let currentObject, currentObject.containerSize == size, !currentObject.isCompleted(at: currentTime) {
            return
        }

        containerSize = size

        // Crear nuevo objeto flotante
        currentObject = OptimizedFloatingObject(
            type: nextFloatingType(),
            containerSize: size,
            size: floatingSize(for: size),
            startEdge: FloatingEdge.random(),
            startTime: currentTime
        )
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

    func updateAnimation(at currentTime: Double) {
        // Esta función se llama desde el CADisplayLink para actualizar animaciones
        if let object = currentObject {
            swayAngle = object.calculateSwayAngle(at: currentTime)
        }
    }
}

// MARK: - Optimized Prototype View

struct OptimizedPrototypeView: View {
    // Gestores optimizados
    @StateObject private var sceneManager = OptimizedSceneManager()
    @StateObject private var starManager = OptimizedStarManager()
    @StateObject private var floatingManager = OptimizedFloatingObjectManager()

    private var lastSize: CGSize = .zero

    var body: some View {
        GeometryReader { geometry in
            let maxDimension = max(geometry.size.width, geometry.size.height)
            let baseStarSize = maxDimension * StarConfiguration.sizeRatio
            let minimumDistance = max(baseStarSize * StarConfiguration.minDistanceMultiplier, 
                                     maxDimension * StarConfiguration.minDistanceRatio)

            ZStack {
                Color.black
                    .ignoresSafeArea()

                ZStack {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.black,
                                    Color(red: 0.03, green: 0.05, blue: 0.18),
                                    Color.black.opacity(0.85)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .ignoresSafeArea()

                    // Estrellas parpadeantes
                    ForEach(starManager.stars) { star in
                        OptimizedTwinklingStarView(star: star, sceneTime: sceneManager.currentTime)
                    }

                    // Objeto flotante optimizado
                    if let floatingObject = floatingManager.currentObject {
                        optimizedFloatingView(for: floatingObject, at: sceneManager.currentTime)
                            .shadow(color: Color.white.opacity(0.25), radius: 12)
                    }
                }
                .opacity(sceneManager.sceneHasEnded ? 0 : sceneManager.sceneOpacity)
            }
            .onAppear {
                setupScene(for: geometry.size, baseSize: baseStarSize, minDistance: minimumDistance)
                sceneManager.startScene()
            }
            .onChange(of: geometry.size) { newSize in
                guard !sceneManager.sceneHasEnded else { return }
                let dynamicMax = max(newSize.width, newSize.height)
                let dynamicBaseSize = dynamicMax * StarConfiguration.sizeRatio
                let dynamicMinDistance = max(dynamicBaseSize * StarConfiguration.minDistanceMultiplier, 
                                           dynamicMax * StarConfiguration.minDistanceRatio)

                setupScene(for: newSize, baseSize: dynamicBaseSize, minDistance: dynamicMinDistance, force: true)
            }
            .onDisappear {
                cleanupManagers()
            }
        }
    }

    private func setupScene(for size: CGSize, baseSize: CGFloat, minDistance: CGFloat, force: Bool = false) {
        starManager.regenerateStarsIfNeeded(for: size, baseSize: baseSize, minDistance: minDistance, force: force)
        floatingManager.ensureFloatingObject(for: size, currentTime: sceneManager.currentTime, force: force)
    }

    private func cleanupManagers() {
        starManager.cleanup()
        floatingManager.cleanup()
        sceneManager.reset()
    }

    @ViewBuilder
    private func optimizedFloatingView(for floatingObject: OptimizedFloatingObject, at currentTime: Double) -> some View {
        let position = floatingObject.calculatePosition(at: currentTime)
        let rotation = floatingObject.calculateSwayAngle(at: currentTime)

        Group {
            switch floatingObject.type {
            case .symbol(let name):
                Image(systemName: name)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white.opacity(0.85))
            case .shape(let shape):
                shape
                    .fill(Color.cyan.opacity(0.6))
            case .image(let name):
                Image(name)
                    .resizable()
                    .scaledToFit()
            }
        }
        .frame(width: floatingObject.size.width, height: floatingObject.size.height)
        .position(position)
        .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Optimized Star View

/// Vista de estrella optimizada que calcula animación basada en tiempo real
struct OptimizedTwinklingStarView: View {
    let star: OptimizedStar
    let sceneTime: Double

    @State private var animationPhase: Double = 0

    var body: some View {
        let elapsed = sceneTime
        let animationProgress = (elapsed / star.duration).truncatingRemainder(dividingBy: 1.0)
        let scale = star.scale + (1.0 - star.scale) * abs(sin(animationProgress * 2 * .pi))
        let opacity = star.opacity + (1.0 - star.opacity) * abs(sin(animationProgress * 2 * .pi))

        Image(systemName: "star.fill")
            .font(.system(size: star.size))
            .foregroundStyle(.yellow)
            .scaleEffect(scale)
            .opacity(opacity)
            .position(star.position)
    }
}

// MARK: - Optimized Star Model

struct OptimizedStar: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let duration: Double
    let scale: CGFloat
    let opacity: Double
}

#Preview {
    OptimizedPrototypeView()
}
