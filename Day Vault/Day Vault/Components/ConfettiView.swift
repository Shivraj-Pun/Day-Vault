import SwiftUI

struct ConfettiView: View {
    @Binding var isActive: Bool
    
    @State private var particles: [ConfettiParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
            }
        }
        .allowsHitTesting(false)
        .onChange(of: isActive) { _, newValue in
            if newValue {
                burst()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    isActive = false
                }
            }
        }
    }
    
    private func burst() {
        let screenCenter = CGPoint(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY - 100)
        let colors: [Color] = [
            .red, .orange, .yellow, .green, .blue, .purple, .pink,
            Color(hue: 0.08, saturation: 0.8, brightness: 0.95),
            Color(hue: 0.55, saturation: 0.7, brightness: 0.9)
        ]
        
        var newParticles: [ConfettiParticle] = []
        
        for i in 0..<40 {
            let particle = ConfettiParticle(
                id: i,
                color: colors.randomElement()!,
                size: CGFloat.random(in: 4...10),
                position: screenCenter,
                opacity: 1.0
            )
            newParticles.append(particle)
        }
        
        particles = newParticles
        
        // Animate each particle
        for i in 0..<particles.count {
            let angle = Double.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 80...250)
            let targetX = screenCenter.x + cos(angle) * distance
            let targetY = screenCenter.y + sin(angle) * distance + CGFloat.random(in: 50...200)
            
            withAnimation(.easeOut(duration: Double.random(in: 1.0...2.0))) {
                particles[i].position = CGPoint(x: targetX, y: targetY)
                particles[i].opacity = 0
            }
        }
        
        // Clean up
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            particles.removeAll()
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id: Int
    var color: Color
    var size: CGFloat
    var position: CGPoint
    var opacity: Double
}
