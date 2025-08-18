//
//  ContentView.swift
//  TestViews
//
//  Created by Daniel Jesus Callisaya Hidalgo on 22/7/25.
//

import SwiftUI

struct ContentView: View {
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
                        .fill(idx == currentPage ? Color.primary : Color.secondary.opacity(0.3))
                        .frame(width: 8, height: 8)
                        .animation(.easeInOut(duration: 0.2), value: currentPage)
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.top, 16)
    }
    
    // MARK: - Classic Animation Views
    
    @ViewBuilder
    private func pulsingScaleView() -> some View {
        VStack {
            Image(systemName: "star.fill")
                .font(.system(size: 64))
                .scaleEffect(isAnimatingScale ? 1.5 : 1.0)
                .foregroundStyle(.yellow)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        isAnimatingScale = true
                    }
                }
        }
    }
    
    @ViewBuilder
    private func rotatingView() -> some View {
        VStack {
            Image(systemName: "arrow.2.circlepath")
                .font(.system(size: 64))
                .foregroundStyle(.blue)
                .rotationEffect(.degrees(isAnimatingRotation ? 360 : 0))
                .onAppear {
                    withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                        isAnimatingRotation = true
                    }
                }
        }
    }
    
    @ViewBuilder
    private func opacityView() -> some View {
        VStack {
            Image(systemName: "star.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
                .opacity(isAnimatingOpacity ? 0.2 : 1.0)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                        isAnimatingOpacity = true
                    }
                }
        }
    }
    
    @ViewBuilder
    private func springView() -> some View {
        VStack {
            Image(systemName: "star.fill")
                .font(.system(size: 64))
                .foregroundStyle(.purple)
                .scaleEffect(tapScale)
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
            Image(systemName: "star.fill")
                .font(.system(size: 64))
                .foregroundStyle(.mint)
                .symbolEffect(.bounce.up, options: .repeating)
        }
    }
    
    @ViewBuilder
    private func symbolEffectView<T: SymbolEffect>(effect: T, name: String, color: Color) -> some View where T: IndefiniteSymbolEffect {
        VStack {
            Image(systemName: "star.fill")
                .font(.system(size: 64))
                .foregroundStyle(color)
                .symbolEffect(effect)
        }
    }
    
    @ViewBuilder
    private func variableColorView() -> some View {
        VStack {
            Image(systemName: "wifi")
                .font(.system(size: 64))
                .foregroundStyle(.indigo)
                .symbolEffect(.variableColor.iterative.reversing)
        }
        .frame(minHeight: 80)
    }
    
    @ViewBuilder
    private func appearDisappearView() -> some View {
        VStack {
            if showAppearSymbol {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.red)
                    .symbolEffect(.appear, options: .speed(0.8))
                    .transition(.opacity.combined(with: .scale))
            } else {
                Image(systemName: "circle.dashed")
                    .font(.system(size: 64))
                    .foregroundStyle(.gray.opacity(0.3))
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .frame(minHeight: 80)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.5)) {
                showAppearSymbol.toggle()
            }
        }
    }
    
    @ViewBuilder
    private func replaceView() -> some View {
        VStack {
            Image(systemName: useStarSymbol ? "star.fill" : "heart.fill")
                .font(.system(size: 64))
                .foregroundStyle(.pink)
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(minHeight: 80)
        .onTapGesture {
            useStarSymbol.toggle()
        }
    }
}

#Preview {
    ContentView()
}
