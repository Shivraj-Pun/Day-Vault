import SwiftUI

struct StreakBadge: View {
    var streak: Int
    @State private var isGlowing = false
    @State private var appeared = false
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: streak > 0 ? "flame.fill" : "flame")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(
                    streak > 0
                    ? LinearGradient(colors: [.orange, .red], startPoint: .bottom, endPoint: .top)
                    : LinearGradient(colors: [.gray, .gray], startPoint: .bottom, endPoint: .top)
                )
                .scaleEffect(isGlowing ? 1.15 : 1.0)
                .shadow(color: streak > 0 ? .orange.opacity(0.5) : .clear, radius: isGlowing ? 8 : 0)
            
            VStack(alignment: .leading, spacing: 1) {
                Text("\(streak)")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .contentTransition(.numericText())
                
                Text(streak == 1 ? "day" : "days")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(
                    streak > 0 ? Color.orange.opacity(0.2) : Color(.systemGray5),
                    lineWidth: 1
                )
        )
        .scaleEffect(appeared ? 1 : 0.8)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                appeared = true
            }
            if streak > 0 {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isGlowing = true
                }
            }
        }
    }
}
