//
//  AppTheme.swift
//  Day Vault
//
//  Central design tokens for the app.
//

import SwiftUI

// MARK: - App Accent & Theme Colors

extension Color {
    /// Primary accent used for buttons, links, highlights
    static let appAccent = Color(red: 0.35, green: 0.44, blue: 0.97) // Warm periwinkle-indigo
    
    /// Secondary accent for gradients pairing
    static let appAccentSecondary = Color(red: 0.56, green: 0.35, blue: 0.97)
    
    /// Accent gradient
    static var appGradient: LinearGradient {
        LinearGradient(
            colors: [appAccent, appAccentSecondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Warm surface tint for cards
    static let cardSurface = Color(.systemGray6).opacity(0.6)
}
