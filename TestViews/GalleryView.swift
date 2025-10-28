//
//  GalleryView.swift
//  TestViews
//
//  Vista de galería que muestra todas las animaciones disponibles en un grid
//

import SwiftUI

// MARK: - Animation Item Model

struct AnimationItem: Identifiable {
    let id = UUID()
    let title: String
    let viewBuilder: () -> AnyView
    
    init(title: String, @ViewBuilder content: @escaping () -> some View) {
        self.title = title
        self.viewBuilder = { AnyView(content()) }
    }
}

// MARK: - Gallery View

struct GalleryView: View {

    // Grid layout configuration
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    // Animation items
    private var animationItems: [AnimationItem] {
        [
            AnimationItem(title: "Escala") {
                AnimationLibrary.PulsingScaleView()
            },
            AnimationItem(title: "Rotación") {
                AnimationLibrary.RotatingView()
            },
            AnimationItem(title: "Opacidad") {
                AnimationLibrary.OpacityFadeView()
            },
            AnimationItem(title: "Resorte") {
                AnimationLibrary.SpringScaleView()
            },
            AnimationItem(title: "Pulse") {
                pulseSymbolView()
            },
            AnimationItem(title: "Bounce") {
                bounceSymbolView()
            },
            AnimationItem(title: "Scale Up") {
                scaleUpSymbolView()
            },
            AnimationItem(title: "Variable Color") {
                AnimationLibrary.VariableColorView()
            },
            AnimationItem(title: "Appear") {
                appearDisappearView()
            },
            AnimationItem(title: "Replace") {
                replaceView()
            }
        ]
    }

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(animationItems) { item in
                        VStack(spacing: 8) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(.secondary)

                            item.viewBuilder()
                                .frame(height: 100)
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationTitle("Galería de Animaciones")
            .background(Color(.systemGroupedBackground))
        }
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
    GalleryView()
}
