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
    
    // Control de ciclo - para alternar colores
    @State private var cycleCount: Int = 0
    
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
                
                // Círculo - Alterna entre blanco y negro
                Circle()
                    .fill(circleColor)
                    .frame(width: 50, height: 50)
                    .scaleEffect(circleScale)
                    .opacity(circleOpacity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                
                // Cuadrado - Alterna entre negro y blanco
                Rectangle()
                    .fill(squareColor)
                    .frame(width: 50, height: 50)
                    .scaleEffect(squareScale)
                    .opacity(squareOpacity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                
                // Triángulo - Alterna entre blanco y negro
                Triangle()
                    .fill(triangleColor)
                    .frame(width: 50, height: 50)
                    .scaleEffect(triangleScale)
                    .opacity(triangleOpacity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                
                // Indicador de estado (opcional, para debug)
                VStack {
                    Spacer()
                    HStack(spacing: 20) {
                        statusIndicator(title: "●", opacity: circleOpacity, color: circleColor)
                        statusIndicator(title: "■", opacity: squareOpacity, color: squareColor)
                        statusIndicator(title: "▲", opacity: triangleOpacity, color: triangleColor)
                    }
                    .padding(.bottom, 50)
                }
            }
            .onAppear {
                startInfiniteCycle(for: geometry.size)
            }
        }
    }
    
    /// Colores alternados para cada forma según el ciclo
    private var circleColor: Color {
        cycleCount % 2 == 0 ? .white : .black
    }
    
    private var squareColor: Color {
        cycleCount % 2 == 0 ? .black : .white
    }
    
    private var triangleColor: Color {
        cycleCount % 2 == 0 ? .white : .black
    }
    
    /// Indicador visual del estado de cada forma
    private func statusIndicator(title: String, opacity: Double, color: Color) -> some View {
        Text(title)
            .font(.system(size: 30))
            .foregroundStyle(color)
            .opacity(opacity)
    }
    
    /// Inicia el ciclo infinito de animaciones: Círculo → Cuadrado → Triángulo → Círculo → ...
    private func startInfiniteCycle(for size: CGSize) {
        let targetScale = maxScale(for: size)
        
        // Resetear el círculo para el nuevo ciclo
        circleScale = 0.01
        circleOpacity = 1.0
        
        // FASE 1: Círculo comienza a crecer
        withAnimation(.easeInOut(duration: animationDuration)) {
            circleScale = targetScale
        }
        
        // FASE 2: A la mitad del círculo (50%), aparece el cuadrado
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration * 0.5) {
            // Resetear y hacer visible el cuadrado
            squareScale = 0.01
            squareOpacity = 1.0
            
            // Comenzar animación del cuadrado
            withAnimation(.easeInOut(duration: animationDuration)) {
                squareScale = targetScale
            }
            
            // Reducir opacidad del círculo
            withAnimation(.easeOut(duration: animationDuration * 0.5)) {
                circleOpacity = 0.2
            }
        }
        
        // FASE 3: A la mitad del cuadrado (50%), aparece el triángulo
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration) {
            // Resetear y hacer visible el triángulo
            triangleScale = 0.01
            triangleOpacity = 1.0
            
            // Comenzar animación del triángulo
            withAnimation(.easeInOut(duration: animationDuration)) {
                triangleScale = targetScale
            }
            
            // Reducir opacidad del cuadrado
            withAnimation(.easeOut(duration: animationDuration * 0.5)) {
                squareOpacity = 0.2
            }
            
            // Desvanecer el círculo completamente
            withAnimation(.easeOut(duration: 0.3)) {
                circleOpacity = 0.0
            }
        }
        
        // FASE 4: A la mitad del triángulo (50%), vuelve a aparecer el círculo
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration * 1.5) {
            // Incrementar el contador de ciclos para alternar colores
            cycleCount += 1
            
            // Desvanecer cuadrado y triángulo progresivamente
            withAnimation(.easeOut(duration: animationDuration * 0.5)) {
                squareOpacity = 0.0
                triangleOpacity = 0.2
            }
            
            // Reiniciar el ciclo con el círculo
            startInfiniteCycle(for: size)
        }
    }
}

// MARK: - Preview

#Preview {
    ShapesPrototypeView()
}


