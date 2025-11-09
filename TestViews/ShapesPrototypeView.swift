//
//  ShapesPrototypeView.swift
//  TestViews
//
//  Vista prototipo con animaciones cíclicas de formas geométricas
//  Círculo → Cuadrado → Triángulo en secuencia infinita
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

// MARK: - Shape Type

/// Tipos de formas en la animación
enum ShapeType: Int, CaseIterable {
    case circle = 0
    case square = 1
    case triangle = 2

    var name: String {
        switch self {
        case .circle: return "Círculo"
        case .square: return "Cuadrado"
        case .triangle: return "Triángulo"
        }
    }

    var symbol: String {
        switch self {
        case .circle: return "●"
        case .square: return "■"
        case .triangle: return "▲"
        }
    }

    /// Siguiente forma en la secuencia
    var next: ShapeType {
        let allCases = ShapeType.allCases
        let currentIndex = allCases.firstIndex(of: self)!
        let nextIndex = (currentIndex + 1) % allCases.count
        return allCases[nextIndex]
    }
}

// MARK: - Shape State

/// Estado de una forma individual
struct ShapeState {
    var isVisible: Bool = false
    var scale: CGFloat = 0.01
    var isAnimating: Bool = false

    mutating func reset() {
        isVisible = false
        scale = 0.01
        isAnimating = false
    }

    mutating func show() {
        isVisible = true
        scale = 0.01
        isAnimating = true
    }

    mutating func hide() {
        isVisible = false
        isAnimating = false
    }
}

// MARK: - Shapes Prototype View

struct ShapesPrototypeView: View {
    // Estados de cada forma
    @State private var circleState = ShapeState()
    @State private var squareState = ShapeState()
    @State private var triangleState = ShapeState()

    // Control del ciclo
    @State private var currentShape: ShapeType = .circle
    @State private var cycleCount: Int = 0
    @State private var timer: Timer?

    // Configuración
    private let shapeDuration: Double = 3.0  // Duración completa de cada forma
    private let baseSize: CGFloat = 100      // Tamaño base de las formas

    var body: some View {
        GeometryReader { geometry in
            let targetScale = calculateTargetScale(for: geometry.size)

            ZStack {
                // Fondo negro
                Color.black
                    .ignoresSafeArea()

                // Círculo
                if circleState.isVisible {
                    Circle()
                        .fill(getColor(for: .circle))
                        .frame(width: baseSize, height: baseSize)
                        .scaleEffect(circleState.scale)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .drawingGroup()
                        .onChange(of: circleState.isAnimating) { _, isAnimating in
                            if isAnimating {
                                withAnimation(.linear(duration: shapeDuration)) {
                                    circleState.scale = targetScale
                                }
                            }
                        }
                }

                // Cuadrado
                if squareState.isVisible {
                    Rectangle()
                        .fill(getColor(for: .square))
                        .frame(width: baseSize, height: baseSize)
                        .scaleEffect(squareState.scale)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .drawingGroup()
                        .onChange(of: squareState.isAnimating) { _, isAnimating in
                            if isAnimating {
                                withAnimation(.linear(duration: shapeDuration)) {
                                    squareState.scale = targetScale
                                }
                            }
                        }
                }

                // Triángulo
                if triangleState.isVisible {
                    Triangle()
                        .fill(getColor(for: .triangle))
                        .frame(width: baseSize, height: baseSize)
                        .scaleEffect(triangleState.scale)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .drawingGroup()
                        .onChange(of: triangleState.isAnimating) { _, isAnimating in
                            if isAnimating {
                                withAnimation(.linear(duration: shapeDuration)) {
                                    triangleState.scale = targetScale
                                }
                            }
                        }
                }

                // Indicadores de estado
                VStack {
                    Spacer()
                    HStack(spacing: 30) {
                        statusIndicator(
                            symbol: ShapeType.circle.symbol,
                            isActive: circleState.isVisible,
                            color: getColor(for: .circle)
                        )
                        statusIndicator(
                            symbol: ShapeType.square.symbol,
                            isActive: squareState.isVisible,
                            color: getColor(for: .square)
                        )
                        statusIndicator(
                            symbol: ShapeType.triangle.symbol,
                            isActive: triangleState.isVisible,
                            color: getColor(for: .triangle)
                        )
                    }
                    .padding(.bottom, 50)
                }
            }
            .onAppear {
                startAnimationCycle()
            }
            .onDisappear {
                stopAnimationCycle()
            }
        }
    }

    // MARK: - Helper Functions

    /// Calcula la escala necesaria para cubrir toda la pantalla
    private func calculateTargetScale(for size: CGSize) -> CGFloat {
        // Calculamos la diagonal de la pantalla para asegurar cobertura completa
        let diagonal = sqrt(pow(size.width, 2) + pow(size.height, 2))
        // Dividimos por el tamaño base para obtener el factor de escala
        let scale = diagonal / baseSize
        // Añadimos un 10% extra para asegurar cobertura total
        return scale * 1.1
    }

    /// Obtiene el color de una forma según el ciclo actual
    private func getColor(for shape: ShapeType) -> Color {
        switch shape {
        case .circle:
            return cycleCount % 2 == 0 ? .white : .black
        case .square:
            return cycleCount % 2 == 0 ? .black : .white
        case .triangle:
            return cycleCount % 2 == 0 ? .white : .black
        }
    }

    /// Indicador visual del estado de cada forma
    private func statusIndicator(symbol: String, isActive: Bool, color: Color) -> some View {
        Text(symbol)
            .font(.system(size: 36, weight: .bold))
            .foregroundStyle(color)
            .opacity(isActive ? 1.0 : 0.3)
            .scaleEffect(isActive ? 1.2 : 1.0)
            .animation(.easeInOut(duration: 0.3), value: isActive)
    }

    /// Obtiene el estado de una forma específica
    private func getState(for shape: ShapeType) -> Binding<ShapeState> {
        switch shape {
        case .circle: return $circleState
        case .square: return $squareState
        case .triangle: return $triangleState
        }
    }

    // MARK: - Animation Control

    /// Inicia el ciclo de animación con un Timer preciso
    private func startAnimationCycle() {
        // Resetear todos los estados
        circleState.reset()
        squareState.reset()
        triangleState.reset()

        // Iniciar con el círculo
        currentShape = .circle
        showShape(.circle)

        // Timer que se ejecuta cada 0.1 segundos para control preciso
        var elapsedTime: Double = 0
        let timerInterval: Double = 0.1

        timer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: true) { _ in
            elapsedTime += timerInterval

            // Al 50% del tiempo (1.5s), mostrar la siguiente forma
            let halfDuration = shapeDuration * 0.5

            // Redondeamos para evitar problemas de precisión de punto flotante
            let roundedTime = round(elapsedTime * 10) / 10

            // Lógica basada en el tiempo transcurrido
            switch roundedTime {
            case halfDuration:
                // Al 50% de la forma actual, mostrar la siguiente
                showShape(currentShape.next)

            case shapeDuration:
                // Al 100% de la forma actual, ocultarla y avanzar
                hideShape(currentShape)
                currentShape = currentShape.next

                // Resetear el tiempo y continuar el ciclo
                elapsedTime = 0

                // Cada 3 formas (un ciclo completo), incrementar el contador para cambiar colores
                if currentShape == .circle {
                    cycleCount += 1
                }

            default:
                break
            }
        }
    }

    /// Detiene el ciclo de animación
    private func stopAnimationCycle() {
        timer?.invalidate()
        timer = nil
    }

    /// Muestra una forma específica
    private func showShape(_ shape: ShapeType) {
        switch shape {
        case .circle:
            circleState.show()
        case .square:
            squareState.show()
        case .triangle:
            triangleState.show()
        }

        #if DEBUG
        print("[\(Date())] Mostrando \(shape.name) - Ciclo: \(cycleCount)")
        #endif
    }

    /// Oculta una forma específica
    private func hideShape(_ shape: ShapeType) {
        switch shape {
        case .circle:
            circleState.hide()
        case .square:
            squareState.hide()
        case .triangle:
            triangleState.hide()
        }

        #if DEBUG
        print("[\(Date())] Ocultando \(shape.name)")
        #endif
    }
}

// MARK: - Preview

#Preview {
    ShapesPrototypeView()
}
