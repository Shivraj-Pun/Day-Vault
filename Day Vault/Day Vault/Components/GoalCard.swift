import SwiftUI

struct GoalCard: View {
    var goal: Goal
    var progress: Double
    var onReinitialize: () -> Void
    var onComplete: () -> Void
    
    @State private var appeared = false
    @State private var showReinitSheet = false
    @State private var newDeadline = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                if let category = goal.category {
                    Image(systemName: category.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(category.color)
                        .frame(width: 32, height: 32)
                        .background(category.color.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.title)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .lineLimit(2)
                    
                    if let category = goal.category {
                        Text(category.displayName)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Overdue or deadline badge
                if goal.isOverdue {
                    overdueBadge
                } else if let days = goal.daysRemaining {
                    deadlineBadge(days: days)
                }
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color(.systemGray5))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(
                            goal.isOverdue
                            ? LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing)
                            : (goal.category?.gradient ?? LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                        )
                        .frame(width: geo.size.width * progress, height: 6)
                        .animation(.spring(response: 0.8, dampingFraction: 0.7), value: progress)
                }
            }
            .frame(height: 6)
            
            // Action buttons for overdue goals
            if goal.isOverdue {
                HStack(spacing: 10) {
                    Button(action: {
                        showReinitSheet = true
                    }) {
                        Label("New Deadline", systemImage: "arrow.counterclockwise")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.15))
                            .foregroundStyle(.orange)
                            .clipShape(Capsule())
                    }
                    
                    Button(action: onComplete) {
                        Label("Complete", systemImage: "checkmark")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.green.opacity(0.15))
                            .foregroundStyle(.green)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    goal.isOverdue ? Color.red.opacity(0.2) : Color.clear,
                    lineWidth: 1.5
                )
        )
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        .scaleEffect(appeared ? 1 : 0.95)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                appeared = true
            }
        }
        .sheet(isPresented: $showReinitSheet) {
            reinitializeSheet
        }
    }
    
    // MARK: - Subviews
    
    private var overdueBadge: some View {
        Text("OVERDUE")
            .font(.system(.caption2, design: .rounded, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.red.gradient, in: Capsule())
            .scaleEffect(appeared ? 1.0 : 0.8)
            .animation(
                .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                value: appeared
            )
    }
    
    private func deadlineBadge(days: Int) -> some View {
        HStack(spacing: 3) {
            Image(systemName: "clock")
                .font(.caption2)
            Text("\(days)d")
                .font(.system(.caption2, design: .rounded, weight: .semibold))
        }
        .foregroundStyle(days <= 3 ? .orange : .secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule().fill(days <= 3 ? Color.orange.opacity(0.1) : Color(.systemGray6))
        )
    }
    
    private var reinitializeSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.orange.gradient)
                
                Text("Set a New Deadline")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                
                Text("Keep your momentum going by setting a new target date for \"\(goal.title)\"")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                
                DatePicker("New Deadline", selection: $newDeadline, in: Date()..., displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                
                Button(action: {
                    onReinitialize()
                    showReinitSheet = false
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                }) {
                    Text("Set Deadline")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showReinitSheet = false }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
