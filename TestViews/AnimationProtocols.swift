//
//  AnimationProtocols.swift
//  TestViews
//
//  Protocolos y tipos para mejorar la arquitectura de animaciones
//

import SwiftUI

// MARK: - Content Types

// MARK: - Memory Management

/// Protocolo para objetos que necesitan limpieza de recursos
protocol Cleanupable {
    func cleanup()
}
