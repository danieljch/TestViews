//
//  PrototypeView.swift
//  TestViews
//
//  Vista prototipo con estrellas parpadeantes y objetos flotantes (refactorizada)
//

import SwiftUI

struct PrototypeView: View {
    // Gestores de la escena
    @StateObject private var starManager = StarManager()
    @StateObject private var floatingObjectManager = FloatingObjectManager()
    @StateObject private var sceneManager = PrototypeSceneManager()

    private var lastSize: CGSize = .zero

    var body: some View {
        GeometryReader { geometry in
            let maxDimension = max(geometry.size.width, geometry.size.height)
            let baseStarSize = maxDimension * 0.0590625
            let minimumDistance = max(baseStarSize * 2.5, maxDimension * 0.14)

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
                        AnimationLibrary.TwinklingView(
                            iconName: "star.fill",
                            color: .yellow,
                            iconSize: star.size,
                            duration: star.duration,
                            scale: star.scale,
                            opacity: star.opacity
                        )
                        .position(star.position)
                    }

                    // Objeto flotante
                    if let floatingObject = floatingObjectManager.currentObject {
                        floatingView(for: floatingObject)
                            .frame(width: floatingObject.size.width, height: floatingObject.size.height)
                            .position(floatingObjectManager.calculateFloatingPosition() ?? .zero)
                            .rotationEffect(.degrees(floatingObjectManager.swayAngle))
                            .shadow(color: Color.white.opacity(0.25), radius: 12)
                    }
                }
                .opacity(sceneManager.sceneHasEnded ? 0 : sceneManager.sceneOpacity)
            }
            .onAppear {
                setupScene(for: geometry.size, baseSize: baseStarSize, minDistance: minimumDistance)
                sceneManager.startSceneLifecycle()
            }
            .onChange(of: geometry.size) { newSize in
                guard !sceneManager.sceneHasEnded else { return }
                let dynamicMax = max(newSize.width, newSize.height)
                let dynamicBaseSize = dynamicMax * 0.0590625
                let dynamicMinDistance = max(dynamicBaseSize * 2.5, dynamicMax * 0.14)

                setupScene(for: newSize, baseSize: dynamicBaseSize, minDistance: dynamicMinDistance, force: true)
            }
            .onDisappear {
                cleanupManagers()
            }
        }
    }

    private func setupScene(for size: CGSize, baseSize: CGFloat, minDistance: CGFloat, force: Bool = false) {
        starManager.regenerateStarsIfNeeded(for: size, baseSize: baseSize, minDistance: minDistance, force: force)
        floatingObjectManager.ensureFloatingObject(for: size, force: force)
    }

    private func cleanupManagers() {
        starManager.cleanup()
        floatingObjectManager.cleanup()
        sceneManager.cleanup()
    }

    @ViewBuilder
    private func floatingView(for floatingObject: FloatingObject) -> some View {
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
}

#Preview {
    PrototypeView()
}
