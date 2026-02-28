import SwiftUI

struct ActivityCard: View {
    var activity: Activity
    @State private var isExpanded = false
    @State private var appeared = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Main row
            HStack(spacing: 14) {
                // Category icon
                Image(systemName: activity.category.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(activity.category.color)
                    .frame(width: 44, height: 44)
                    .background(activity.category.color.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(activity.title)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                    
                    HStack(spacing: 6) {
                        Text(activity.category.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text("·")
                            .foregroundStyle(.quaternary)
                        
                        Text(timeAgo(activity.date))
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(activity.duration)")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(activity.category.color)
                    Text("min")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            
            // Expandable notes
            if isExpanded && !activity.notes.isEmpty {
                Divider()
                    .padding(.vertical, 10)
                
                Text(activity.notes)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(nil)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(activity.category.color.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .onTapGesture {
            if !activity.notes.isEmpty {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
            }
        }
        .scaleEffect(appeared ? 1 : 0.95)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                appeared = true
            }
        }
    }
    
    private func timeAgo(_ date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        let minutes = Int(interval / 60)
        let hours = Int(interval / 3600)
        let days = Int(interval / 86400)
        
        if minutes < 1 { return "just now" }
        if minutes < 60 { return "\(minutes)m ago" }
        if hours < 24 { return "\(hours)h ago" }
        if days == 1 { return "yesterday" }
        return "\(days)d ago"
    }
}
