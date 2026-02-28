//
//  Data Model.swift
//  Day Vault
//
//  Created by GEU on 27/02/26.
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Activity Category

enum ActivityCategory: String, CaseIterable, Codable, Identifiable {
    case academics, coding, creative, health, extracurricular, career, leisure
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .academics: return "Academics"
        case .coding: return "Coding & Projects"
        case .creative: return "Creative"
        case .health: return "Health & Fitness"
        case .extracurricular: return "Extracurricular"
        case .career: return "Career"
        case .leisure: return "Leisure"
        }
    }
    
    var icon: String {
        switch self {
        case .academics: return "book.fill"
        case .coding: return "laptopcomputer"
        case .creative: return "paintbrush.fill"
        case .health: return "heart.fill"
        case .extracurricular: return "person.3.fill"
        case .career: return "briefcase.fill"
        case .leisure: return "gamecontroller.fill"
        }
    }
    
    var emoji: String {
        switch self {
        case .academics: return "📚"
        case .coding: return "💻"
        case .creative: return "🎨"
        case .health: return "💪"
        case .extracurricular: return "🤝"
        case .career: return "📊"
        case .leisure: return "🎮"
        }
    }
    
    var color: Color {
        switch self {
        case .academics: return Color(.systemIndigo)              // Indigo
        case .coding: return Color(red: 0.56, green: 0.35, blue: 0.97)  // Warm violet
        case .creative: return Color(red: 0.96, green: 0.42, blue: 0.42) // Soft coral
        case .health: return Color(red: 0.2, green: 0.78, blue: 0.64)    // Fresh mint
        case .extracurricular: return Color(red: 1.0, green: 0.62, blue: 0.25) // Warm amber
        case .career: return Color(red: 0.2, green: 0.6, blue: 0.86)     // Sky blue
        case .leisure: return Color(red: 0.98, green: 0.46, blue: 0.56)  // Warm pink
        }
    }
    
    var gradient: LinearGradient {
        LinearGradient(
            colors: [color, color.opacity(0.65)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Activity (Journal Entry)

@Model
final class Activity {
    var id: UUID
    var title: String
    var categoryRaw: String
    var duration: Int  // in minutes
    var date: Date
    var notes: String
    var linkedGoalId: UUID?
    
    var category: ActivityCategory {
        get { ActivityCategory(rawValue: categoryRaw) ?? .academics }
        set { categoryRaw = newValue.rawValue }
    }
    
    init(title: String, category: ActivityCategory, duration: Int, date: Date = Date(), notes: String = "", linkedGoalId: UUID? = nil) {
        self.id = UUID()
        self.title = title
        self.categoryRaw = category.rawValue
        self.duration = duration
        self.date = date
        self.notes = notes
        self.linkedGoalId = linkedGoalId
    }
}

// MARK: - Goal

@Model
final class Goal {
    var id: UUID
    var title: String
    var categoryRaw: String?
    var deadline: Date?
    var isCompleted: Bool
    var createdAt: Date
    var completedAt: Date?
    
    var category: ActivityCategory? {
        get {
            guard let raw = categoryRaw else { return nil }
            return ActivityCategory(rawValue: raw)
        }
        set { categoryRaw = newValue?.rawValue }
    }
    
    var isOverdue: Bool {
        guard let deadline = deadline, !isCompleted else { return false }
        return Date() > deadline
    }
    
    var daysRemaining: Int? {
        guard let deadline = deadline, !isCompleted else { return nil }
        return Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: deadline)).day
    }
    
    init(title: String, category: ActivityCategory? = nil, deadline: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.categoryRaw = category?.rawValue
        self.deadline = deadline
        self.isCompleted = false
        self.createdAt = Date()
        self.completedAt = nil
    }
    
    func reinitializeDeadline(to newDeadline: Date) {
        self.deadline = newDeadline
    }
    
    func markCompleted() {
        self.isCompleted = true
        self.completedAt = Date()
    }
}

// MARK: - User Profile

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var selectedCategoriesRaw: [String]
    var profileImageData: Data?
    var joinedDate: Date
    
    var selectedCategories: [ActivityCategory] {
        get { selectedCategoriesRaw.compactMap { ActivityCategory(rawValue: $0) } }
        set { selectedCategoriesRaw = newValue.map(\.rawValue) }
    }
    
    init(name: String, selectedCategories: [ActivityCategory] = []) {
        self.id = UUID()
        self.name = name
        self.selectedCategoriesRaw = selectedCategories.map(\.rawValue)
        self.joinedDate = Date()
    }
}
