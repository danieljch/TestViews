//
//  ComparisonView.swift
//  TestViews
//
//  Vista que compara diferentes tipos de contenido con animaciones básicas
//

import SwiftUI

struct ComparisonView: View {
    var body: some View {
        VStack(spacing: 0) {

            // --- Top Section: SF Symbols ---
            sectionView(title: "SF Symbols") {
                HStack(spacing: 24) {
                    AnimationLibrary.PulsingScaleView(iconSize: 44)
                    AnimationLibrary.RotatingView(iconSize: 44)
                    AnimationLibrary.OpacityFadeView(iconSize: 44)
                    AnimationLibrary.SpringScaleView(iconSize: 44)
                }
            }

            // --- Middle Section: PNG Image ---
            sectionView(title: "Imagen PNG") {
                HStack(spacing: 24) {
                    AnimationLibrary.PulsingScaleView(imageName: "cat1", size: 50)
                    AnimationLibrary.RotatingView(imageName: "cat1", size: 50)
                    AnimationLibrary.OpacityFadeView(imageName: "cat1", size: 50)
                    AnimationLibrary.SpringScaleView(imageName: "cat1", size: 50)
                }
            }

            // --- Bottom Section: Shape ---
            sectionView(title: "Shape") {
                HStack(spacing: 24) {
                    let shape = Capsule()
                    let capsuleWidth: CGFloat = 80
                    let capsuleHeight: CGFloat = 40 // 2:1 aspect ratio

                    AnimationLibrary.PulsingScaleView(shape: shape, color: .cyan, width: capsuleWidth, height: capsuleHeight)
                    AnimationLibrary.RotatingView(shape: shape, color: .cyan, width: capsuleWidth, height: capsuleHeight)
                    AnimationLibrary.OpacityFadeView(shape: shape, color: .cyan, width: capsuleWidth, height: capsuleHeight)
                    AnimationLibrary.SpringScaleView(shape: shape, color: .cyan, width: capsuleWidth, height: capsuleHeight)
                }
            }
        }
        .padding(.vertical)
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea(.all)
    }

    /// Helper view builder for creating sections
    @ViewBuilder
    private func sectionView<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .padding(.bottom, 16)

            content()

            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 30)
    }
}

#Preview {
    ComparisonView()
}
