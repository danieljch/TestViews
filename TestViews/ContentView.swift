//
//  ContentView.swift
//  TestViews
//
//  Created by Daniel Jesus Callisaya Hidalgo on 22/7/25.
//

import SwiftUI

struct ContentView: View {
    // MARK: - Constants
    private let demoIconSize: CGFloat = 64
    
    // States para animaciones clásicas
    @State private var isAnimatingScale = false
    @State private var isAnimatingRotation = false
    @State private var isAnimatingOpacity = false
    @State private var tapScale: CGFloat = 1.0
    
    // States para SymbolEffects
    @State private var showAppearSymbol = false
    @State private var useStarSymbol = true
    
    // Estado para paginación
    @State private var currentPage: Int = 0
    
    // Modelo simple de páginas: título + vista
    private var pages: [(title: String, AnyView)] {
        [
            ("1. Escala", AnyView(pulsingScaleView())),
            ("2. Rotación", AnyView(rotatingView())),
            ("3. Opacidad", AnyView(opacityView())),
            ("4. Resorte", AnyView(springView())),
            // SymbolEffect (iOS 17+)
            ("Pulse", AnyView(symbolEffectView(effect: .pulse.byLayer, name: "Pulse", color: .orange))),
            ("Bounce", AnyView(symbolEffectView(effect: .bounce.down, name: "Bounce", color: .cyan))),
            ("Scale Up", AnyView(scaleUpView())),
            ("Variable Color", AnyView(variableColorView())),
            ("Appear", AnyView(appearDisappearView())),
            ("Replace", AnyView(replaceView()))
        ]
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Título dinámico
            Text(pages.indices.contains(currentPage) ? pages[currentPage].title : "Animaciones")
                .font(.title)
                .fontWeight(.bold)
                .animation(nil, value: currentPage)
            
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    VStack(spacing: 12) {
                        pages[index].1
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                    }
                    .tag(index)
                    .padding(24)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Indicadores de página
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { idx in
                    Circle()
                        .fill(idx == currentPage ? Color.accentColor : Color.secondary.opacity(0.3))
                        .frame(
                            width: idx == currentPage ? 10 : 8,
                            height: idx == currentPage ? 10 : 8
                        )
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentPage)
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.top, 16)
    }
    
    // MARK: - Helper Functions
    
    @ViewBuilder
    private func createDemoIcon(_ systemName: String, color: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: demoIconSize))
            .foregroundStyle(color)
    }
    
    // MARK: - Classic Animation Views
    
    @ViewBuilder
    private func pulsingScaleView() -> some View {
        VStack {
            createDemoIcon("star.fill", color: .yellow)
                .scaleEffect(isAnimatingScale ? 1.5 : 1.0)
                .accessibilityLabel("Estrella con animación de escala")
                .onAppear {
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        isAnimatingScale = true
                    }
                }
                .onDisappear {
                    isAnimatingScale = false
                }
        }
    }
    
    @ViewBuilder
    private func rotatingView() -> some View {
        VStack {
            createDemoIcon("arrow.2.circlepath", color: .blue)
                .rotationEffect(.degrees(isAnimatingRotation ? 360 : 0))
                .accessibilityLabel("Flecha rotatoria")
                .onAppear {
                    withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                        isAnimatingRotation = true
                    }
                }
                .onDisappear {
                    isAnimatingRotation = false
                }
        }
    }
    
    @ViewBuilder
    private func opacityView() -> some View {
        VStack {
            createDemoIcon("star.fill", color: .green)
                .opacity(isAnimatingOpacity ? 0.2 : 1.0)
                .accessibilityLabel("Estrella con animación de opacidad")
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                        isAnimatingOpacity = true
                    }
                }
                .onDisappear {
                    isAnimatingOpacity = false
                }
        }
    }
    
    @ViewBuilder
    private func springView() -> some View {
        VStack {
            createDemoIcon("star.fill", color: .purple)
                .scaleEffect(tapScale)
                .accessibilityLabel("Estrella interactiva")
                .accessibilityHint("Toca para ver animación con resorte")
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                        tapScale = tapScale == 1.0 ? 1.8 : 1.0
                    }
                }
        }
    }
    
    // MARK: - SymbolEffect Views
    
    @ViewBuilder
    private func scaleUpView() -> some View {
        VStack {
            if #available(iOS 17.0, *) {
                createDemoIcon("star.fill", color: .mint)
                    .symbolEffect(.bounce.up, options: .repeating)
                    .accessibilityLabel("Estrella con efecto bounce")
            } else {
                createDemoIcon("star.fill", color: .mint)
                    .accessibilityLabel("Estrella animada")
            }
        }
    }
    
    @ViewBuilder
    private func symbolEffectView<T: SymbolEffect>(effect: T, name: String, color: Color) -> some View where T: IndefiniteSymbolEffect {
        VStack {
            if #available(iOS 17.0, *) {
                createDemoIcon("star.fill", color: color)
                    .symbolEffect(effect)
                    .accessibilityLabel("Estrella con efecto \(name)")
            } else {
                createDemoIcon("star.fill", color: color)
                    .accessibilityLabel("Estrella animada")
            }
        }
    }
    
    @ViewBuilder
    private func variableColorView() -> some View {
        VStack {
            if #available(iOS 17.0, *) {
                createDemoIcon("wifi", color: .indigo)
                    .symbolEffect(.variableColor.iterative.reversing)
                    .accessibilityLabel("Icono WiFi con color variable")
            } else {
                createDemoIcon("wifi", color: .indigo)
                    .accessibilityLabel("Icono WiFi")
            }
        }
        .frame(minHeight: 80)
    }
    
    @ViewBuilder
    private func appearDisappearView() -> some View {
        VStack {
            if showAppearSymbol {
                if #available(iOS 17.0, *) {
                    createDemoIcon("checkmark.circle.fill", color: .red)
                        .symbolEffect(.appear, options: .speed(0.8))
                        .transition(.opacity.combined(with: .scale))
                        .accessibilityLabel("Marca de verificación")
                } else {
                    createDemoIcon("checkmark.circle.fill", color: .red)
                        .transition(.opacity.combined(with: .scale))
                        .accessibilityLabel("Marca de verificación")
                }
            } else {
                createDemoIcon("circle.dashed", color: .gray.opacity(0.3))
                    .transition(.opacity.combined(with: .scale))
                    .accessibilityLabel("Círculo vacío")
            }
        }
        .frame(minHeight: 80)
        .accessibilityHint("Toca para alternar visibilidad")
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.5)) {
                showAppearSymbol.toggle()
            }
        }
    }
    
    @ViewBuilder
    private func replaceView() -> some View {
        VStack {
            if #available(iOS 17.0, *) {
                createDemoIcon(useStarSymbol ? "star.fill" : "heart.fill", color: .pink)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityLabel(useStarSymbol ? "Estrella" : "Corazón")
            } else {
                createDemoIcon(useStarSymbol ? "star.fill" : "heart.fill", color: .pink)
                    .accessibilityLabel(useStarSymbol ? "Estrella" : "Corazón")
            }
        }
        .frame(minHeight: 80)
        .accessibilityHint("Toca para cambiar símbolo")
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.35)) {
                useStarSymbol.toggle()
            }
        }
    }
}

#Preview {
    ContentView()
}
