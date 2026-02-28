//
//  AppBackground.swift
//  Day Vault
//

import SwiftUI

struct AppBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        let hour = Calendar.current.component(.hour, from: Date())
        
        ZStack {
            // Time-of-day aware gradient
            LinearGradient(
                colors: gradientColors(for: hour),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Subtle warm orb top-left
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.appAccent.opacity(colorScheme == .dark ? 0.04 : 0.06),
                            Color.clear
                        ],
                        center: .topLeading,
                        startRadius: 80,
                        endRadius: 400
                    )
                )
                .frame(width: 500, height: 500)
                .offset(x: -100, y: -200)
            
            // Subtle cool orb bottom-right
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.appAccentSecondary.opacity(colorScheme == .dark ? 0.04 : 0.05),
                            Color.clear
                        ],
                        center: .bottomTrailing,
                        startRadius: 40,
                        endRadius: 350
                    )
                )
                .frame(width: 450, height: 450)
                .offset(x: 150, y: 300)
        }
        .ignoresSafeArea()
    }
    
    private func gradientColors(for hour: Int) -> [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 0.06, green: 0.06, blue: 0.1),
                Color(red: 0.08, green: 0.07, blue: 0.12),
                Color(red: 0.05, green: 0.05, blue: 0.09)
            ]
        }
        
        switch hour {
        case 5..<12: // Morning: Warm peach
            return [
                Color(red: 0.99, green: 0.97, blue: 0.94),
                Color(.systemBackground),
                Color(red: 0.97, green: 0.95, blue: 0.93)
            ]
        case 12..<17: // Afternoon: Clean
            return [
                Color(red: 0.96, green: 0.97, blue: 0.99),
                Color(.systemBackground),
                Color(red: 0.95, green: 0.96, blue: 0.98)
            ]
        default: // Evening: Cool slate
            return [
                Color(red: 0.94, green: 0.95, blue: 0.98),
                Color(.systemBackground),
                Color(red: 0.93, green: 0.93, blue: 0.97)
            ]
        }
    }
}
