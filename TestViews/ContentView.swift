//
//  ContentView.swift
//  TestViews
//
//  Created by Daniel Jesus Callisaya Hidalgo on 22/7/25.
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
        }
    }
}

// MARK: - Comparison View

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


// MARK: - Gallery View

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

// MARK: - Prototype View

struct PrototypeView: View {
    // Number of stars to display, updated to 7
    private let starCount = 7
    
    // State to store the random positions, generated once
    @State private var starPositions: [CGPoint] = []
    // State to store the calculated size of the stars
    @State private var starSize: CGFloat = 20.0 // Default size
    // State to store the calculated minimum distance
    @State private var calculatedMinimumDistance: CGFloat = 90.0 // Default distance
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Black background
                Color.black
                    .ignoresSafeArea()
                
                // Place stars at the pre-calculated random positions
                ForEach(0..<starPositions.count, id: \.self) { index in
                    ZStack {
                        // Visualization of the restriction area
                        Circle()
                            .stroke(Color.red.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [5]))
                            .frame(width: calculatedMinimumDistance * 2, height: calculatedMinimumDistance * 2)
                        
                        // The star itself, now with dynamic size
                        AnimationLibrary.TwinklingView(iconName: "star.fill", iconSize: starSize)
                    }
                    .position(starPositions[index])
                }
            }
            .onAppear {
                // Generate positions and dynamic values only if they haven't been created yet.
                if starPositions.isEmpty {
                    // Determine the largest dimension of the screen.
                    let maxDimension = max(geometry.size.width, geometry.size.height)
                    
                    // Calculate dynamic values based on the largest dimension.
                    self.starSize = maxDimension * 0.03 // 3% of the largest dimension
                    self.calculatedMinimumDistance = maxDimension * 0.15 // 15% of the largest dimension
                    
                    generateStarPositions(within: geometry.size)
                }
            }
        }
    }
    
    /// Generates valid star positions with a minimum distance and screen bounds constraint.
    private func generateStarPositions(within size: CGSize) {
        var positions: [CGPoint] = []
        // The padding from each edge is the radius of the circle, ensuring it's fully visible.
        let padding = calculatedMinimumDistance
        
        // Failsafe to prevent an infinite loop on small screens or with tight constraints.
        var attempts = 0
        let maxAttempts = 2000 // Increased attempts for more complex constraints

        // Ensure the spawn area is valid before trying to generate positions.
        guard size.width > padding * 2 && size.height > padding * 2 else {
            // Not enough space to place even one star without it being cut off.
            return
        }
        
        while positions.count < starCount && attempts < maxAttempts {
            // Generate positions within the safe area (inset by the padding).
            let newPosition = CGPoint(
                x: .random(in: padding..<(size.width - padding)),
                y: .random(in: padding..<(size.height - padding))
            )
            
            // Check if the new position is valid before adding it.
            if isPositionValid(newPosition, existingPositions: positions) {
                positions.append(newPosition)
            }
            
            attempts += 1
        }
        
        // Update the state once all valid positions are generated.
        self.starPositions = positions
    }
    
    /// Checks if a new position is far enough from all existing positions.
    private func isPositionValid(_ newPosition: CGPoint, existingPositions: [CGPoint]) -> Bool {
        for existingPosition in existingPositions {
            let distance = distanceBetween(newPosition, and: existingPosition)
            if distance < calculatedMinimumDistance {
                // Position is too close to an existing one, so it's invalid
                return false
            }
        }
        // Position is valid if it's not too close to any other star
        return true
    }
    
    /// Calculates the Euclidean distance between two points.
    private func distanceBetween(_ p1: CGPoint, and p2: CGPoint) -> CGFloat {
        return sqrt(pow(p2.x - p1.x, 2) + pow(p2.y - p1.y, 2))
    }
}


#Preview {
    ContentView()
}

