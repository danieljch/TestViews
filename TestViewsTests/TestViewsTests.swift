//
//  TestViewsTests.swift
//  TestViewsTests
//
//  Tests unitarios básicos para las funcionalidades de la aplicación
//

import Testing
import SwiftUI
@testable import TestViews

struct TestViewsTests {

    @Test("AnimationLibrary inicialización básica")
    func testAnimationLibraryInitialization() async throws {
        // Test de inicialización básica de animaciones
        let pulsingView = AnimationLibrary.PulsingScaleView()
        #expect(pulsingView != nil)

        let rotatingView = AnimationLibrary.RotatingView()
        #expect(rotatingView != nil)

        let fadeView = AnimationLibrary.OpacityFadeView()
        #expect(fadeView != nil)

        let springView = AnimationLibrary.SpringScaleView()
        #expect(springView != nil)
    }

    @Test("AnimationLibrary con parámetros personalizados")
    func testAnimationLibraryWithCustomParameters() async throws {
        // Test de inicialización con parámetros personalizados
        let customPulsing = AnimationLibrary.PulsingScaleView(
            iconName: "heart.fill",
            color: .red,
            iconSize: 100
        )
        #expect(customPulsing != nil)

        let customRotating = AnimationLibrary.RotatingView(
            iconName: "arrow.clockwise",
            color: .blue,
            iconSize: 80,
            duration: 3.0,
            angle: 45.0
        )
        #expect(customRotating != nil)
    }

    @Test("AnimationLibrary con imágenes")
    func testAnimationLibraryWithImages() async throws {
        // Test de animaciones con imágenes
        let imagePulsing = AnimationLibrary.PulsingScaleView(imageName: "cat1", size: 64)
        #expect(imagePulsing != nil)

        let imageRotating = AnimationLibrary.RotatingView(imageName: "cat1", size: 64)
        #expect(imageRotating != nil)
    }

    @Test("AnimationLibrary con formas")
    func testAnimationLibraryWithShapes() async throws {
        // Test de animaciones con formas personalizadas
        let circle = Circle()
        let shapePulsing = AnimationLibrary.PulsingScaleView(
            shape: circle,
            color: .green,
            width: 100,
            height: 100
        )
        #expect(shapePulsing != nil)

        let rectangle = Rectangle()
        let shapeRotating = AnimationLibrary.RotatingView(
            shape: rectangle,
            color: .purple,
            width: 120,
            height: 80
        )
        #expect(shapeRotating != nil)
    }

    @Test("AnimationProtocols tipos de animación")
    func testAnimationTypes() async throws {
        // Test de tipos de animación
        let pulseType = AnimationType.pulse(duration: 1.5, scale: 1.3)
        #expect(pulseType.recommendedDuration == 1.5)

        let rotateType = AnimationType.rotate(duration: 2.0, angle: 30.0)
        #expect(rotateType.recommendedDuration == 2.0)

        let springType = AnimationType.spring(maxScale: 2.0)
        #expect(springType.recommendedDuration == 0.4)
    }

    @Test("AnimationProtocols configuración")
    func testAnimationConfiguration() async throws {
        // Test de configuración de animaciones
        let defaultConfig = AnimationConfiguration.default
        #expect(defaultConfig.enableAnimations == true)
        #expect(defaultConfig.animationSpeed == 1.0)
        #expect(defaultConfig.reduceMotion == false)

        let reducedMotionConfig = AnimationConfiguration.reducedMotion
        #expect(reducedMotionConfig.enableAnimations == false)
        #expect(reducedMotionConfig.reduceMotion == true)
    }

    @Test("StarManager inicialización")
    func testStarManager() async throws {
        let starManager = StarManager()

        // Test inicial - debería estar vacío
        #expect(starManager.stars.isEmpty == true)
        #expect(starManager.isGenerating == false)
    }

    @Test("FloatingObjectManager inicialización")
    func testFloatingObjectManager() async throws {
        let floatingManager = FloatingObjectManager()

        // Test inicial - debería estar vacío
        #expect(floatingManager.currentObject == nil)
        #expect(floatingManager.progress == 0)
        #expect(floatingManager.swayAngle == 0)
    }

    @Test("PrototypeSceneManager inicialización")
    func testPrototypeSceneManager() async throws {
        let sceneManager = PrototypeSceneManager()

        // Test inicial - escena debería estar oculta
        #expect(sceneManager.sceneOpacity == 0)
        #expect(sceneManager.sceneHasEnded == false)
    }

    @Test("FloatingObjectType tipos disponibles")
    func testFloatingObjectTypes() async throws {
        let types = FloatingObjectType.orderedSequence

        // Debería tener símbolos, formas e imágenes
        let symbols = types.filter { if case .symbol = $0 { return true } else { return false } }
        let shapes = types.filter { if case .shape = $0 { return true } else { return false } }
        let images = types.filter { if case .image = $0 { return true } else { return false } }

        #expect(!symbols.isEmpty)
        #expect(!shapes.isEmpty)
        #expect(!images.isEmpty)
    }

    @Test("FloatingEdge casos disponibles")
    func testFloatingEdges() async throws {
        let edges = FloatingEdge.allCases

        // Debería tener 4 direcciones
        #expect(edges.count == 4)
        #expect(edges.contains(.top))
        #expect(edges.contains(.bottom))
        #expect(edges.contains(.leading))
        #expect(edges.contains(.trailing))
    }

    @Test("Memory management cleanup")
    func testCleanupableProtocol() async throws {
        let starManager = StarManager()
        let floatingManager = FloatingObjectManager()
        let sceneManager = PrototypeSceneManager()

        // Los gestores deberían implementar Cleanupable
        #expect(starManager is Cleanupable)
        #expect(floatingManager is Cleanupable)
        #expect(sceneManager is Cleanupable)

        // Después de cleanup deberían estar en estado inicial
        starManager.cleanup()
        floatingManager.cleanup()
        sceneManager.cleanup()

        #expect(starManager.stars.isEmpty)
        #expect(floatingManager.currentObject == nil)
        #expect(sceneManager.sceneOpacity == 0)
    }

    @Test("Performance manager singleton")
    func testAnimationPerformanceManager() async throws {
        let manager1 = AnimationPerformanceManager.shared
        let manager2 = AnimationPerformanceManager.shared

        // Debería ser singleton
        #expect(manager1 === manager2)
    }
}
