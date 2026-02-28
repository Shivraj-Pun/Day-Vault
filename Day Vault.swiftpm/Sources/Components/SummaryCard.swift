import SwiftUI

struct SummaryCard: View {
    var title: String
    var value: Int
    var icon: String = "clock.fill"
    var color: Color = .blue
    
    @State private var displayValue: Int = 0
    @State private var appeared = false
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color.opacity(0.8))
                Text(title)
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            
            Text("\(displayValue)")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(color)
                .contentTransition(.numericText())
            
            Text("minutes")
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [color.opacity(0.2), color.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: color.opacity(0.08), radius: 12, y: 6)
        .scaleEffect(appeared ? 1 : 0.9)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                appeared = true
            }
            // Animated counting effect
            animateCount(to: value)
        }
        .onChange(of: value) { _, newValue in
            animateCount(to: newValue)
        }
    }
    
    private func animateCount(to target: Int) {
        let steps = min(target, 30)
        guard steps > 0 else {
            displayValue = target
            return
        }
        
        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.03) {
                withAnimation(.easeOut(duration: 0.1)) {
                    displayValue = Int(Double(target) * Double(i) / Double(steps))
                }
            }
        }
    }
}
