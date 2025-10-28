//
//  ShapesPrototypeView.swift
//  TestViews
//
//  Vista prototipo con animaciones cíclicas de formas geométricas
//  Círculo → Cuadrado → Triángulo en secuencia
//

import SwiftUI

// MARK: - Triangle Shape

/// Forma personalizada de triángulo equilátero
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Triángulo apuntando hacia arriba
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Shape Animation State

/// Estados de animación para cada forma
enum ShapeAnimationState {
    case idle
    case animating
    case completed
}

// MARK: - Shapes Prototype View

struct ShapesPrototypeView: View {
    // Estados de escala para cada forma
    @State private var circleScale: CGFloat = 0.01
    @State private var squareScale: CGFloat = 0.01
    @State private var triangleScale: CGFloat = 0.01
    
    // Estados de opacidad
    @State private var circleOpacity: Double = 1.0
    @State private var squareOpacity: Double = 0.0
    @State private var triangleOpacity: Double = 0.0
    
    // Duración de animación para cada forma
    private let animationDuration: Double = 3.0
    
    // Tamaño máximo (debe cubrir toda la pantalla con diagonal)
    private func maxScale(for size: CGSize) -> CGFloat {
        let diagonal = sqrt(pow(size.width, 2) + pow(size.height, 2))
        return diagonal / 50 // Dividido por un tamaño base pequeño
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Fondo negro
                Color.black
                    .ignoresSafeArea()
                
                // Círculo - Primera forma
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .scaleEffect(circleScale)
                    .opacity(circleOpacity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                
                // Cuadrado - Segunda forma
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.purple, Color.pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .scaleEffect(squareScale)
                    .opacity(squareOpacity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                
                // Triángulo - Tercera forma
                Triangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.orange, Color.yellow],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 50, height: 50)
                    .scaleEffect(triangleScale)
                    .opacity(triangleOpacity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                
                // Indicador de estado (opcional, para debug)
                VStack {
                    Spacer()
                    HStack(spacing: 20) {
                        statusIndicator(title: "●", opacity: circleOpacity, color: .cyan)
                        statusIndicator(title: "■", opacity: squareOpacity, color: .pink)
                        statusIndicator(title: "▲", opacity: triangleOpacity, color: .yellow)
                    }
                    .padding(.bottom, 50)
                }
            }
            .onAppear {
                startAnimationCycle(for: geometry.size)
            }
        }
    }
    
    /// Indicador visual del estado de cada forma
    private func statusIndicator(title: String, opacity: Double, color: Color) -> some View {
        Text(title)
            .font(.system(size: 30))
            .foregroundStyle(color)
            .opacity(opacity)
    }
    
    /// Inicia el ciclo completo de animaciones
    private func startAnimationCycle(for size: CGSize) {
        let targetScale = maxScale(for: size)
        
        // Reiniciar todos los estados
        circleScale = 0.01
        squareScale = 0.01
        triangleScale = 0.01
        circleOpacity = 1.0
        squareOpacity = 0.0
        triangleOpacity = 0.0
        
        // FASE 1: Círculo comienza a crecer
        withAnimation(.easeInOut(duration: animationDuration)) {
            circleScale = targetScale
        }
        
        // FASE 2: A la mitad del círculo (50%), aparece el cuadrado
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration * 0.5) {
            // Hacer visible el cuadrado
            squareOpacity = 1.0
            
            // Comenzar animación del cuadrado
            withAnimation(.easeInOut(duration: animationDuration)) {
                squareScale = targetScale
            }
            
            // Opcional: Reducir opacidad del círculo para ver mejor el cuadrado
            withAnimation(.easeOut(duration: animationDuration * 0.5)) {
                circleOpacity = 0.3
            }
        }
        
        // FASE 3: A la mitad del cuadrado (50%), aparece el triángulo
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration * 0.5 + animationDuration * 0.5) {
            // Hacer visible el triángulo
            triangleOpacity = 1.0
            
            // Comenzar animación del triángulo
            withAnimation(.easeInOut(duration: animationDuration)) {
                triangleScale = targetScale
            }
            
            // Opcional: Reducir opacidad del cuadrado
            withAnimation(.easeOut(duration: animationDuration * 0.5)) {
                squareOpacity = 0.3
            }
        }
        
        // FASE 4: Al finalizar todo, reiniciar el ciclo
        let totalDuration = animationDuration + animationDuration * 0.5 + animationDuration * 0.5 + animationDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration + 0.5) {
            // Fade out de todas las formas
            withAnimation(.easeOut(duration: 0.5)) {
                circleOpacity = 0.0
                squareOpacity = 0.0
                triangleOpacity = 0.0
            }
            
            // Reiniciar el ciclo
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                startAnimationCycle(for: size)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ShapesPrototypeView()
}

