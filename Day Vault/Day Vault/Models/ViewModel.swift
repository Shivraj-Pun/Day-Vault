//
//  ViewModel.swift
//  Day Vault
//
//  Created by GEU on 27/02/26.
//

import Foundation
import SwiftUI
import SwiftData
import Combine

// MARK: - Activity ViewModel

@Observable
final class ActivityViewModel {
    var modelContext: ModelContext
    
    // Nudge state
    var overdueGoals: [Goal] = []
    var showNudge: Bool = false
    var nudgeMessage: String = ""
    
    // UI state
    var todayEntryCount: Int = 0
    var currentStreak: Int = 0
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        refresh()
    }
    
    // MARK: - CRUD
    
    func addActivity(title: String, category: ActivityCategory, duration: Int, notes: String = "", linkedGoalId: UUID? = nil) {
        let activity = Activity(title: title, category: category, duration: duration, notes: notes, linkedGoalId: linkedGoalId)
        modelContext.insert(activity)
        try? modelContext.save()
        refresh()
    }
    
    func deleteActivity(_ activity: Activity) {
        modelContext.delete(activity)
        try? modelContext.save()
        refresh()
    }
    
    func addGoal(title: String, category: ActivityCategory?, deadline: Date?) {
        let goal = Goal(title: title, category: category, deadline: deadline)
        modelContext.insert(goal)
        try? modelContext.save()
        
        // Schedule notification if deadline is set
        if let deadline = deadline {
            NotificationManager.shared.scheduleDeadlineNudge(for: goal.id, title: title, deadline: deadline)
        }
        refresh()
    }
    
    func reinitializeGoalDeadline(_ goal: Goal, to newDeadline: Date) {
        goal.reinitializeDeadline(to: newDeadline)
        try? modelContext.save()
        NotificationManager.shared.scheduleDeadlineNudge(for: goal.id, title: goal.title, deadline: newDeadline)
        refresh()
    }
    
    func completeGoal(_ goal: Goal) {
        goal.markCompleted()
        try? modelContext.save()
        NotificationManager.shared.cancelNotification(for: goal.id)
        refresh()
    }
    
    func deleteGoal(_ goal: Goal) {
        NotificationManager.shared.cancelNotification(for: goal.id)
        modelContext.delete(goal)
        try? modelContext.save()
        refresh()
    }
    
    // MARK: - Queries
    
    func fetchActivities(for date: Date? = nil) -> [Activity] {
        var descriptor = FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        if let date = date {
            let start = Calendar.current.startOfDay(for: date)
            let end = Calendar.current.date(byAdding: .day, value: 1, to: start)!
            descriptor.predicate = #Predicate<Activity> { activity in
                activity.date >= start && activity.date < end
            }
        }
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func fetchAllActivities() -> [Activity] {
        let descriptor = FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func fetchGoals(activeOnly: Bool = false) -> [Goal] {
        var descriptor = FetchDescriptor<Goal>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        if activeOnly {
            descriptor.predicate = #Predicate<Goal> { goal in
                goal.isCompleted == false
            }
        }
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func fetchProfile() -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return (try? modelContext.fetch(descriptor))?.first
    }
    
    func saveProfile(name: String, categories: [ActivityCategory], imageData: Data? = nil) {
        if let existing = fetchProfile() {
            existing.name = name
            existing.selectedCategories = categories
            if let imageData = imageData {
                existing.profileImageData = imageData
            }
        } else {
            let profile = UserProfile(name: name, selectedCategories: categories)
            profile.profileImageData = imageData
            modelContext.insert(profile)
        }
        try? modelContext.save()
    }
    
    // MARK: - Statistics
    
    func dailyTotal(for date: Date = Date()) -> Int {
        fetchActivities(for: date).map(\.duration).reduce(0, +)
    }
    
    func weeklyTotal() -> Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return fetchAllActivities()
            .filter { $0.date >= weekAgo }
            .map(\.duration)
            .reduce(0, +)
    }
    
    func weeklyData() -> [(date: Date, minutes: Int, category: ActivityCategory)] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let activities = fetchAllActivities().filter { $0.date >= weekAgo }
        
        return activities.map { activity in
            (date: Calendar.current.startOfDay(for: activity.date),
             minutes: activity.duration,
             category: activity.category)
        }
    }
    
    func categoryBreakdown() -> [(category: ActivityCategory, minutes: Int)] {
        let all = fetchAllActivities()
        var breakdown: [ActivityCategory: Int] = [:]
        for activity in all {
            breakdown[activity.category, default: 0] += activity.duration
        }
        return breakdown.map { ($0.key, $0.value) }
            .sorted { $0.minutes > $1.minutes }
    }
    
    func totalHoursLogged() -> Double {
        Double(fetchAllActivities().map(\.duration).reduce(0, +)) / 60.0
    }
    
    func totalEntryCount() -> Int {
        fetchAllActivities().count
    }
    
    func calculateStreak() -> Int {
        let allActivities = fetchAllActivities()
        guard !allActivities.isEmpty else { return 0 }
        
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        
        // Get unique days with entries
        let daysWithEntries = Set(allActivities.map { cal.startOfDay(for: $0.date) })
        
        // Check if today has entries; if not, start from yesterday
        var checkDate = daysWithEntries.contains(today) ? today : cal.date(byAdding: .day, value: -1, to: today)!
        
        var streak = 0
        while daysWithEntries.contains(checkDate) {
            streak += 1
            checkDate = cal.date(byAdding: .day, value: -1, to: checkDate)!
        }
        
        return streak
    }
    
    func longestStreak() -> Int {
        let allActivities = fetchAllActivities()
        guard !allActivities.isEmpty else { return 0 }
        
        let cal = Calendar.current
        let uniqueDays = Set(allActivities.map { cal.startOfDay(for: $0.date) }).sorted()
        
        var longest = 1
        var current = 1
        
        for i in 1..<uniqueDays.count {
            let diff = cal.dateComponents([.day], from: uniqueDays[i-1], to: uniqueDays[i]).day ?? 0
            if diff == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }
        
        return longest
    }
    
    // MARK: - Grouped Activities (for Journal sections)
    
    func groupedActivities() -> [(key: String, activities: [Activity])] {
        let all = fetchAllActivities()
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let yesterday = cal.date(byAdding: .day, value: -1, to: today)!
        
        let grouped = Dictionary(grouping: all) { activity -> String in
            let actDate = cal.startOfDay(for: activity.date)
            if actDate == today {
                return "Today"
            } else if actDate == yesterday {
                return "Yesterday"
            } else {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                return formatter.string(from: activity.date)
            }
        }
        
        // Sort sections: Today first, then Yesterday, then by date descending
        let sortOrder = ["Today": 0, "Yesterday": 1]
        return grouped.map { (key: $0.key, activities: $0.value.sorted { $0.date > $1.date }) }
            .sorted { a, b in
                let aOrder = sortOrder[a.key] ?? 2
                let bOrder = sortOrder[b.key] ?? 2
                if aOrder != bOrder { return aOrder < bOrder }
                return a.key > b.key
            }
    }
    
    // MARK: - Nudge Logic
    
    func refresh() {
        let goals = fetchGoals(activeOnly: true)
        overdueGoals = goals.filter(\.isOverdue)
        todayEntryCount = fetchActivities(for: Date()).count
        currentStreak = calculateStreak()
        
        if !overdueGoals.isEmpty {
            let goalName = overdueGoals.first?.title ?? "your goal"
            nudgeMessage = "⏰ \"\(goalName)\" is past its deadline. Reinitialize or complete it!"
            showNudge = true
        } else if todayEntryCount == 0 {
            nudgeMessage = "✨ You haven't logged anything today. What are you working on?"
            showNudge = true
        } else {
            showNudge = false
        }
    }
    
    // Activities linked to a specific goal
    func activitiesForGoal(_ goal: Goal) -> [Activity] {
        fetchAllActivities().filter { $0.linkedGoalId == goal.id }
    }
    
    func goalProgress(_ goal: Goal) -> Double {
        let linked = activitiesForGoal(goal)
        let totalMinutes = linked.map(\.duration).reduce(0, +)
        // Progress as a ratio relative to a baseline (e.g., 10 hours = fully progressed)
        return min(Double(totalMinutes) / 600.0, 1.0)
    }
}
