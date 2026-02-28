//
//  ProfileHeader.swift
//  Day Vault
//
//  Created by GEU on 27/02/26.
//
import SwiftUI

struct ProfileHeader: View {
    var name: String
    var streak: Int
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.appAccent,
                            Color.appAccentSecondary
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60, height: 60)
                .overlay(
                    Text(String(name.first?.uppercased() ?? "?"))
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(.title2, design: .rounded, weight: .semibold))
                
                Text("Your effort is building.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if streak > 0 {
                StreakBadge(streak: streak)
            }
        }
        .padding(.horizontal)
    }
}
