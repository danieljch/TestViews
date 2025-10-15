//
//  ContentView.swift
//  TestViews
//
//  Vista principal con navegación por pestañas entre las diferentes demostraciones
//

import SwiftUI

struct ContentView: View {

    var body: some View {
        TabView {
            // Tab 1: Comparison View
            ComparisonView()
                .tabItem {
                    Label("Comparativa", systemImage: "square.split.2x1")
                }

            // Tab 2: Gallery View
            GalleryView()
                .tabItem {
                    Label("Galería", systemImage: "square.grid.2x2")
                }

            // Tab 3: Prototype View
            PrototypeView()
                .tabItem {
                    Label("Prototipo", systemImage: "wand.and.stars")
                }

            // Tab 4: Optimized Prototype View
            OptimizedPrototypeView()
                .tabItem {
                    Label("Optimizado", systemImage: "bolt.fill")
                }
        }
        .tint(.primary) // Color de acento para las pestañas activas
    }
}

#Preview {
    ContentView()
}


