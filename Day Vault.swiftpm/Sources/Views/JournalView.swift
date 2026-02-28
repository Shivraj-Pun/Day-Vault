import SwiftUI
import SwiftData

struct JournalView: View {
    var vm: ActivityViewModel
    @State private var showAdd = false
    @State private var selectedFilter: ActivityCategory? = nil
    @State private var showConfetti = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Nudge banner
                if vm.showNudge && vm.todayEntryCount == 0 {
                    NudgeBanner(message: "✨ You haven't logged anything today. What are you working on?") {
                        vm.showNudge = false
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                }
                
                // Filter chips
                filterChips
                
                // Entries
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        let sections = filteredSections()
                        
                        if sections.isEmpty {
                            emptyState
                        } else {
                            ForEach(sections, id: \.key) { section in
                                Section {
                                    ForEach(section.activities, id: \.id) { activity in
                                        ActivityCard(activity: activity)
                                            .contextMenu {
                                                Button(role: .destructive) {
                                                    withAnimation(.spring(response: 0.4)) {
                                                        vm.deleteActivity(activity)
                                                    }
                                                } label: {
                                                    Label("Delete", systemImage: "trash")
                                                }
                                            }
                                    }
                                } header: {
                                    HStack {
                                        Text(section.key)
                                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                            .foregroundStyle(.secondary)
                                        Spacer()
                                    }
                                    .padding(.top, 8)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
                .refreshable {
                    vm.refresh()
                }
            }
            .background { AppBackground() }
            .overlay(alignment: .bottomTrailing) {
                FloatingAddButton { showAdd = true }
                    .padding(.trailing, 20)
                    .padding(.bottom, 16)
            }
            .overlay { ConfettiView(isActive: $showConfetti) }
            .navigationTitle("Journal")
            .sheet(isPresented: $showAdd) {
                AddActivityView(vm: vm, showConfetti: $showConfetti)
            }
        }
    }
    
    // MARK: - Filter Chips
    
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterPill(title: "All", isSelected: selectedFilter == nil) {
                    withAnimation(.spring(response: 0.3)) { selectedFilter = nil }
                }
                
                ForEach(ActivityCategory.allCases) { cat in
                    FilterPill(
                        title: cat.emoji + " " + cat.displayName,
                        isSelected: selectedFilter == cat
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedFilter = selectedFilter == cat ? nil : cat
                        }
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 60)
            
            Image(systemName: "book.closed")
                .font(.system(size: 48))
                .foregroundStyle(.quaternary)
            
            Text("No entries yet")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)
            
            Text("Tap the + button to log\nwhat you're working on")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Filtering
    
    private func filteredSections() -> [(key: String, activities: [Activity])] {
        let all = vm.groupedActivities()
        guard let filter = selectedFilter else { return all }
        
        return all.compactMap { section in
            let filtered = section.activities.filter { $0.category == filter }
            return filtered.isEmpty ? nil : (key: section.key, activities: filtered)
        }
    }
}

// MARK: - Filter Pill

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.caption, design: .rounded, weight: .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    Capsule().fill(isSelected ? Color.appAccent.opacity(0.15) : Color(.systemGray6))
                )
                .overlay(
                    Capsule().strokeBorder(isSelected ? Color.appAccent.opacity(0.4) : Color.clear, lineWidth: 1.5)
                )
                .foregroundStyle(isSelected ? Color.appAccent : .secondary)
        }
        .buttonStyle(.plain)
    }
}
