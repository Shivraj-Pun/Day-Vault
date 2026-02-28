import SwiftUI
import Charts
import SwiftData

struct VaultView: View {
    var vm: ActivityViewModel
    @State private var showAdd = false
    @State private var showConfetti = false
    @State private var showAddGoal = false
    @State private var newGoalTitle = ""
    @State private var newGoalCategory: ActivityCategory? = nil
    @State private var newGoalDeadline = Calendar.current.date(byAdding: .month, value: 1, to: Date())!
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 18) {
                    
                    // Nudge banner for overdue goals
                    if vm.showNudge && !vm.overdueGoals.isEmpty {
                        NudgeBanner(message: vm.nudgeMessage) {
                            vm.showNudge = false
                        }
                    }
                    
                    // Top stats row
                    topStatsRow
                    
                    // Today's progress
                    todayProgressSection
                    
                    // Weekly chart
                    weeklyChartSection
                    
                    // Active goals
                    goalsSection
                    
                    // Category breakdown
                    categoryBreakdownSection
                    
                    Spacer().frame(height: 90)
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
            }
            .refreshable { vm.refresh() }
            .background { AppBackground() }
            .overlay(alignment: .bottomTrailing) {
                FloatingAddButton { showAdd = true }
                    .padding(.trailing, 20)
                    .padding(.bottom, 16)
            }
            .overlay { ConfettiView(isActive: $showConfetti) }
            .navigationTitle("Vault")
            .sheet(isPresented: $showAdd) {
                AddActivityView(vm: vm, showConfetti: $showConfetti)
            }
            .sheet(isPresented: $showAddGoal) {
                addGoalSheet
            }
        }
    }
    
    // MARK: - Top Stats Row
    
    private var topStatsRow: some View {
        VStack(spacing: 12) {
            HStack {
                StreakBadge(streak: vm.currentStreak)
                Spacer()
            }
            
            HStack(spacing: 12) {
                SummaryCard(title: "Today", value: vm.dailyTotal(), icon: "sun.max.fill", color: Color(red: 1.0, green: 0.62, blue: 0.25))
                SummaryCard(title: "Week", value: vm.weeklyTotal(), icon: "calendar", color: Color.appAccent)
            }
        }
    }
    
    // MARK: - Today's Progress
    
    private var todayProgressSection: some View {
        sectionCard {
            VStack(spacing: 14) {
                HStack {
                    Text("Today's Focus")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    ProgressRing(
                        progress: min(Double(vm.dailyTotal()) / 120.0, 1.0),
                        lineWidth: 10,
                        size: 76,
                        color: .appAccent,
                        label: "of 2hrs"
                    )
                    
                    VStack(alignment: .leading, spacing: 10) {
                        statRow(icon: "doc.text.fill", label: "Entries", value: "\(vm.fetchActivities(for: Date()).count)")
                        statRow(icon: "clock.fill", label: "Minutes", value: "\(vm.dailyTotal())")
                        statRow(icon: "flame.fill", label: "Streak", value: "\(vm.currentStreak)d")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
    
    private func statRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(width: 14)
            
            Text(label)
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)
            
            Spacer(minLength: 2)
            
            Text(value)
                .font(.system(.caption, design: .rounded, weight: .semibold))
        }
    }
    
    // MARK: - Weekly Chart
    
    private var weeklyChartSection: some View {
        sectionCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("This Week")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                
                let data = weekChartData()
                
                if data.allSatisfy({ $0.minutes == 0 }) {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "chart.bar")
                                .font(.title2)
                                .foregroundStyle(.quaternary)
                            Text("Start logging to see your chart")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 24)
                        Spacer()
                    }
                } else {
                    Chart(data, id: \.id) { item in
                        BarMark(
                            x: .value("Day", item.dayLabel),
                            y: .value("Minutes", item.minutes)
                        )
                        .foregroundStyle(item.color.gradient)
                        .cornerRadius(4)
                    }
                    .frame(height: 140)
                    .chartYAxisLabel("min")
                }
            }
        }
    }
    
    // MARK: - Goals Section
    
    private var goalsSection: some View {
        sectionCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Active Goals")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                    
                    Spacer()
                    
                    Button(action: { showAddGoal = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color.appAccent)
                    }
                }
                
                let goals = vm.fetchGoals(activeOnly: true)
                
                if goals.isEmpty {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "target")
                                .font(.title2)
                                .foregroundStyle(.quaternary)
                            Text("No active goals yet")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 16)
                        Spacer()
                    }
                } else {
                    ForEach(goals, id: \.id) { goal in
                        GoalCard(
                            goal: goal,
                            progress: vm.goalProgress(goal),
                            onReinitialize: {
                                let newDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
                                vm.reinitializeGoalDeadline(goal, to: newDate)
                            },
                            onComplete: {
                                withAnimation(.spring(response: 0.4)) {
                                    vm.completeGoal(goal)
                                }
                                showConfetti = true
                                let impact = UINotificationFeedbackGenerator()
                                impact.notificationOccurred(.success)
                            }
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Category Breakdown
    
    private var categoryBreakdownSection: some View {
        sectionCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Where Your Time Goes")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                
                let breakdown = vm.categoryBreakdown()
                
                if breakdown.isEmpty {
                    HStack {
                        Spacer()
                        Text("Add entries to see your breakdown")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .padding(.vertical, 16)
                        Spacer()
                    }
                } else {
                    let totalMinutes = breakdown.map(\.minutes).reduce(0, +)
                    
                    ForEach(breakdown, id: \.category) { item in
                        VStack(spacing: 6) {
                            HStack(spacing: 10) {
                                Image(systemName: item.category.icon)
                                    .font(.system(size: 12))
                                    .foregroundStyle(item.category.color)
                                    .frame(width: 24, height: 24)
                                    .background(item.category.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                
                                Text(item.category.displayName)
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .lineLimit(1)
                                
                                Spacer(minLength: 4)
                                
                                Text("\(item.minutes)m")
                                    .font(.system(.caption2, design: .rounded, weight: .semibold))
                                    .foregroundStyle(.secondary)
                            }
                            
                            ProgressView(value: totalMinutes > 0 ? Double(item.minutes) / Double(totalMinutes) : 0)
                                .tint(item.category.color)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Section Card
    
    private func sectionCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    // MARK: - Add Goal Sheet
    
    private var addGoalSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Goal Title")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        TextField("e.g., Submit research paper", text: $newGoalTitle)
                            .font(.system(.body, design: .rounded))
                            .padding()
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(ActivityCategory.allCases) { cat in
                                    CategoryPill(category: cat, isSelected: newGoalCategory == cat) {
                                        withAnimation(.spring(response: 0.3)) {
                                            newGoalCategory = newGoalCategory == cat ? nil : cat
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Deadline")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        DatePicker("", selection: $newGoalDeadline, in: Date()..., displayedComponents: .date)
                            .datePickerStyle(.graphical)
                    }
                }
                .padding(20)
            }
            .background { AppBackground() }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddGoal = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        vm.addGoal(title: newGoalTitle, category: newGoalCategory, deadline: newGoalDeadline)
                        newGoalTitle = ""
                        newGoalCategory = nil
                        showAddGoal = false
                        let impact = UINotificationFeedbackGenerator()
                        impact.notificationOccurred(.success)
                    }
                    .disabled(newGoalTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Chart Data
    
    private func weekChartData() -> [ChartDataPoint] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var result: [ChartDataPoint] = []
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        
        for i in (0..<7).reversed() {
            guard let date = cal.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayActivities = vm.fetchActivities(for: date)
            let total = dayActivities.map(\.duration).reduce(0, +)
            let topCategory = Dictionary(grouping: dayActivities, by: \.category)
                .max(by: { $0.value.count < $1.value.count })?
                .key
            
            result.append(ChartDataPoint(
                id: UUID(),
                dayLabel: formatter.string(from: date),
                minutes: total,
                color: topCategory?.color ?? Color(.systemGray4)
            ))
        }
        
        return result
    }
}

struct ChartDataPoint: Identifiable {
    let id: UUID
    let dayLabel: String
    let minutes: Int
    let color: Color
}
