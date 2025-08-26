//
//  ContentView.swift
//  TestViews
//
//  Created by Daniel Jesus Callisaya Hidalgo on 22/7/25.
//



import SwiftUI

struct ContentView: View {
    // Estado para paginación
    @State private var currentPage: Int = 0
    
    // Modelo simple de páginas: título + vista
    private var pages: [(title: String, AnyView)] {
        [
            ("1. Escala", AnyView(AnimationLibrary.PulsingScaleView())),
            ("2. Rotación", AnyView(AnimationLibrary.RotatingView())),
            ("3. Opacidad", AnyView(AnimationLibrary.OpacityFadeView())),
            ("4. Resorte", AnyView(AnimationLibrary.SpringScaleView())),
            // SymbolEffect (iOS 17+)
            ("Pulse", AnyView(pulseSymbolView())),
            ("Bounce", AnyView(bounceSymbolView())),
            ("Scale Up", AnyView(scaleUpSymbolView())),
            ("Variable Color", AnyView(AnimationLibrary.VariableColorView())),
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
    
    // MARK: - SymbolEffect Views using Library
    
    @ViewBuilder
    private func pulseSymbolView() -> some View {
        if #available(iOS 17.0, *) {
            AnimationLibrary.PulseSymbolView(iconName: "star.fill", color: .orange)
        } else {
            AnimationLibrary.PulsingScaleView(iconName: "star.fill", color: .orange)
        }
    }
    
    @ViewBuilder
    private func bounceSymbolView() -> some View {
        if #available(iOS 17.0, *) {
            AnimationLibrary.BounceSymbolView(iconName: "star.fill", color: .cyan)
        } else {
            AnimationLibrary.SpringScaleView(iconName: "star.fill", color: .cyan)
        }
    }
    
    @ViewBuilder
    private func scaleUpSymbolView() -> some View {
        if #available(iOS 17.0, *) {
            AnimationLibrary.BounceSymbolView(iconName: "star.fill", color: .mint)
        } else {
            AnimationLibrary.SpringScaleView(iconName: "star.fill", color: .mint)
        }
    }
    
    @ViewBuilder
    private func appearDisappearView() -> some View {
        if #available(iOS 17.0, *) {
            AnimationLibrary.AppearDisappearView()
        } else {
            AnimationLibrary.OpacityFadeView(iconName: "checkmark.circle.fill", color: .green)
        }
    }
    
    @ViewBuilder
    private func replaceView() -> some View {
        if #available(iOS 17.0, *) {
            AnimationLibrary.ReplaceView()
        } else {
            AnimationLibrary.SpringScaleView(iconName: "heart.fill", color: .pink)
        }
    }
}

#Preview {
    ContentView()
}

