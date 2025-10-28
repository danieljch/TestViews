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
                if circleOpacity > 0 {
                    Circle()
                        .fill(circleColor)
                        .frame(width: 50, height: 50)
                        .scaleEffect(circleScale)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .drawingGroup() // Mejora rendimiento y nitidez
                }
                
                // Cuadrado - Alterna entre negro y blanco
                if squareOpacity > 0 {
                    Rectangle()
                        .fill(squareColor)
                        .frame(width: 50, height: 50)
                        .scaleEffect(squareScale)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .drawingGroup()
                }
                
                // Triángulo - Alterna entre blanco y negro
                if triangleOpacity > 0 {
                    Triangle()
                        .fill(triangleColor)
                        .frame(width: 50, height: 50)
                        .scaleEffect(triangleScale)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .drawingGroup()
                }

                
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
    
    /// Colores alternados para cada forma - cada una es opuesta a la anterior
    /// Patrón: Blanco → Negro → Blanco → Negro → ...
    private var circleColor: Color {
        // Ciclo 0: Blanco, Ciclo 1: Negro, Ciclo 2: Blanco...
        cycleCount % 2 == 0 ? .white : .black
    }
    
    private var squareColor: Color {
        // Siempre opuesto al círculo
        cycleCount % 2 == 0 ? .black : .white
    }
    
    private var triangleColor: Color {
        // Siempre opuesto al cuadrado (igual al círculo)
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
    /// Cada forma aparece exactamente al 50% del crecimiento de la anterior
    private func startInfiniteCycle(for size: CGSize) {
        let targetScale = maxScale(for: size)
        let halfDuration = animationDuration * 0.5  // 1.5s - momento del 50%
        
        // Resetear el círculo para el nuevo ciclo
        circleScale = 0.01
        circleOpacity = 1.0
        
        // ═══════════════════════════════════════════════════════════════
        // CÍRCULO: t=0 → t=3s (duración 3s)
        // ═══════════════════════════════════════════════════════════════
        withAnimation(.linear(duration: animationDuration)) {
            circleScale = targetScale
        }
        
        // ═══════════════════════════════════════════════════════════════
        // CUADRADO aparece al 50% del círculo: t=1.5s
        // CUADRADO dura: t=1.5s → t=4.5s (duración 3s)
        // ═══════════════════════════════════════════════════════════════
        DispatchQueue.main.asyncAfter(deadline: .now() + halfDuration) {
            squareScale = 0.01
            squareOpacity = 1.0
            
            withAnimation(.linear(duration: animationDuration)) {
                squareScale = targetScale
            }
        }
        
        // Círculo desaparece al 100%: t=3s
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration) {
            circleOpacity = 0.0
        }
        
        // ═══════════════════════════════════════════════════════════════
        // TRIÁNGULO aparece al 50% del cuadrado: t=1.5s + 1.5s = t=3s
        // TRIÁNGULO dura: t=3s → t=6s (duración 3s)
        // ═══════════════════════════════════════════════════════════════
        DispatchQueue.main.asyncAfter(deadline: .now() + halfDuration + halfDuration) {
            triangleScale = 0.01
            triangleOpacity = 1.0
            
            withAnimation(.linear(duration: animationDuration)) {
                triangleScale = targetScale
            }
        }
        
        // Cuadrado desaparece al 100%: t=1.5s + 3s = t=4.5s
        DispatchQueue.main.asyncAfter(deadline: .now() + halfDuration + animationDuration) {
            squareOpacity = 0.0
        }
        
        // ═══════════════════════════════════════════════════════════════
        // CÍRCULO reaparece al 50% del triángulo: t=3s + 1.5s = t=4.5s
        // Nuevo ciclo con colores invertidos
        // ═══════════════════════════════════════════════════════════════
        DispatchQueue.main.asyncAfter(deadline: .now() + halfDuration + halfDuration + halfDuration) {
            // Incrementar contador para invertir colores
            cycleCount += 1
            
            // Reiniciar ciclo
            startInfiniteCycle(for: size)
        }
        
        // Triángulo desaparece al 100%: t=3s + 3s = t=6s
        DispatchQueue.main.asyncAfter(deadline: .now() + halfDuration + halfDuration + animationDuration) {
            triangleOpacity = 0.0
        }
    }
}

// MARK: - Preview

#Preview {
    ShapesPrototypeView()
}


