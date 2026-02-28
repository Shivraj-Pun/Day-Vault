import SwiftUI

struct FloatingAddButton: View {
    var action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            ZStack {
                Circle()
                    .fill(Color.appGradient)
                    .frame(width: 58, height: 58)
                    .shadow(color: Color.appAccent.opacity(0.35), radius: 14, y: 6)
                
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .scaleEffect(isPressed ? 0.88 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .padding(.trailing, 24)
        .padding(.bottom, 28)
    }
}
