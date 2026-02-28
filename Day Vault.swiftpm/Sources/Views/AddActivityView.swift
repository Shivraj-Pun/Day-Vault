import SwiftUI
import SwiftData

struct AddActivityView: View {
    @Environment(\.dismiss) var dismiss
    var vm: ActivityViewModel
    @Binding var showConfetti: Bool
    
    @State private var title = ""
    @State private var duration: Double = 30
    @State private var category: ActivityCategory = .academics
    @State private var notes = ""
    @State private var linkedGoal: Goal? = nil
    @State private var showGoalPicker = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                    VStack(spacing: 24) {
                        // Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("What did you work on?")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundStyle(.secondary)
                            
                            TextField("e.g., Studied linear algebra", text: $title)
                                .font(.system(.body, design: .rounded))
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color(.systemGray4), lineWidth: 0.5)
                                )
                        }
                        
                        // Category grid
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Category")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundStyle(.secondary)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                                ForEach(ActivityCategory.allCases) { cat in
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            category = cat
                                        }
                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                        impact.impactOccurred()
                                    }) {
                                        VStack(spacing: 6) {
                                            Image(systemName: cat.icon)
                                                .font(.system(size: 18))
                                                .foregroundStyle(category == cat ? cat.color : .secondary)
                                            
                                            Text(cat.displayName)
                                                .font(.system(size: 9, design: .rounded))
                                                .foregroundStyle(category == cat ? .primary : .secondary)
                                                .lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(category == cat ? cat.color.opacity(0.12) : Color(.systemGray6).opacity(0.6))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .strokeBorder(category == cat ? cat.color.opacity(0.4) : Color.clear, lineWidth: 1.5)
                                        )
                                        .scaleEffect(category == cat ? 1.03 : 1.0)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        // Duration slider
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Duration")
                                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(Int(duration)) min")
                                    .font(.system(.body, design: .rounded, weight: .bold))
                                    .foregroundStyle(category.color)
                                    .contentTransition(.numericText())
                            }
                            
                            Slider(value: $duration, in: 5...240, step: 5) {
                                Text("Duration")
                            }
                            .tint(category.color)
                            
                            HStack {
                                Text("5 min")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                Spacer()
                                Text("4 hrs")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        
                        // Notes
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Reflection (optional)")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundStyle(.secondary)
                            
                            TextEditor(text: $notes)
                                .font(.system(.body, design: .rounded))
                                .frame(minHeight: 80)
                                .padding(8)
                                .scrollContentBackground(.hidden)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color(.systemGray4), lineWidth: 0.5)
                                )
                        }
                        
                        // Link to goal (optional)
                        let activeGoals = vm.fetchGoals(activeOnly: true)
                        if !activeGoals.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Link to a goal (optional)")
                                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                                    .foregroundStyle(.secondary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(activeGoals, id: \.id) { goal in
                                            Button(action: {
                                                withAnimation(.spring(response: 0.3)) {
                                                    linkedGoal = linkedGoal?.id == goal.id ? nil : goal
                                                }
                                            }) {
                                                Text(goal.title)
                                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 8)
                                                    .background(
                                                        Capsule().fill(linkedGoal?.id == goal.id ? category.color.opacity(0.15) : Color(.systemGray6))
                                                    )
                                                    .overlay(
                                                        Capsule().strokeBorder(linkedGoal?.id == goal.id ? category.color.opacity(0.4) : Color.clear, lineWidth: 1.5)
                                                    )
                                                    .foregroundStyle(linkedGoal?.id == goal.id ? category.color : .secondary)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                        }
                        
                        Spacer().frame(height: 20)
                    }
                    .padding()
                }
                .scrollDismissesKeyboard(.interactively)
            .background { AppBackground() }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: saveEntry) {
                        Text("Save")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    
    private func saveEntry() {
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        vm.addActivity(
            title: title,
            category: category,
            duration: Int(duration),
            notes: notes,
            linkedGoalId: linkedGoal?.id
        )
        
        // Check if this triggers a milestone
        let entryCount = vm.totalEntryCount()
        let streak = vm.calculateStreak()
        if entryCount == 1 || entryCount % 10 == 0 || streak == 7 || streak == 30 {
            showConfetti = true
        }
        
        dismiss()
    }
}
