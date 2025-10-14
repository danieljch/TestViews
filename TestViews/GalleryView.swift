//
//  GalleryView.swift
//  TestViews
//
//  Vista de galería que muestra todas las animaciones disponibles en un grid
//

import SwiftUI

struct GalleryView: View {

    // Grid layout configuration
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    // Animation items
    private var animationItems: [(title: String, AnyView)] {
        [
            ("Escala", AnyView(AnimationLibrary.PulsingScaleView())),
            ("Rotación", AnyView(AnimationLibrary.RotatingView())),
            ("Opacidad", AnyView(AnimationLibrary.OpacityFadeView())),
            ("Resorte", AnyView(AnimationLibrary.SpringScaleView())),
            ("Pulse", AnyView(pulseSymbolView())),
            ("Bounce", AnyView(bounceSymbolView())),
            ("Scale Up", AnyView(scaleUpSymbolView())),
            ("Variable Color", AnyView(AnimationLibrary.VariableColorView())),
            ("Appear", AnyView(appearDisappearView())),
            ("Replace", AnyView(replaceView()))
        ]
    }

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(animationItems.indices, id: \.self) { index in
                        let item = animationItems[index]

                        VStack(spacing: 8) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(.secondary)

                            item.1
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
