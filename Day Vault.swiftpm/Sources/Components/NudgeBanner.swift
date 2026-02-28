import SwiftUI

struct NudgeBanner: View {
    var message: String
    var onDismiss: () -> Void
    @State private var appeared = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: nudgeIcon)
                .font(.system(size: 22))
                .foregroundStyle(nudgeColor)
            
            Text(message)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .lineLimit(2)
            
            Spacer()
            
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    appeared = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onDismiss()
                }
            }) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 28, height: 28)
                    .background(Color(.systemGray5), in: Circle())
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(nudgeColor.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
        .offset(y: appeared ? 0 : -60)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
                appeared = true
            }
        }
    }
    
    private var nudgeIcon: String {
        if message.contains("⏰") { return "bell.badge.fill" }
        if message.contains("✨") { return "sparkles" }
        return "lightbulb.fill"
    }
    
    private var nudgeColor: Color {
        if message.contains("⏰") { return .orange }
        if message.contains("✨") { return .purple }
        return .blue
    }
}
