//
//  NotificationManager.swift
//  Day Vault
//
//  Created by GEU on 27/02/26.
//

import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    // MARK: - Permission
    
    func requestPermission(completion: @escaping (Bool) -> Void = { _ in }) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func checkPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized)
            }
        }
    }
    
    // MARK: - Deadline Nudge
    
    func scheduleDeadlineNudge(for goalId: UUID, title: String, deadline: Date) {
        // Cancel existing notification for this goal
        cancelNotification(for: goalId)
        
        let content = UNMutableNotificationContent()
        content.title = "⏰ Deadline Reached!"
        content.body = "Your goal \"\(title)\" has reached its deadline. Time to check in — reinitialize or celebrate completing it!"
        content.sound = .default
        content.categoryIdentifier = "GOAL_DEADLINE"
        content.userInfo = ["goalId": goalId.uuidString]
        
        // Schedule at the deadline time
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: deadline)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "deadline_\(goalId.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
        
        // Also schedule a follow-up nudge 24 hours after deadline
        let followUpContent = UNMutableNotificationContent()
        followUpContent.title = "🔄 Still working on it?"
        followUpContent.body = "\"\(title)\" was due yesterday. Set a new deadline to keep your momentum going!"
        followUpContent.sound = .default
        followUpContent.userInfo = ["goalId": goalId.uuidString]
        
        if let followUpDate = Calendar.current.date(byAdding: .day, value: 1, to: deadline) {
            let followUpComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: followUpDate)
            let followUpTrigger = UNCalendarNotificationTrigger(dateMatching: followUpComponents, repeats: false)
            
            let followUpRequest = UNNotificationRequest(
                identifier: "followup_\(goalId.uuidString)",
                content: followUpContent,
                trigger: followUpTrigger
            )
            
            UNUserNotificationCenter.current().add(followUpRequest)
        }
    }
    
    // MARK: - Daily Reminder
    
    func scheduleDailyReminder(at hour: Int = 20, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "📝 Day Vault"
        content.body = "Take a moment to log what you worked on today. Your future self will thank you!"
        content.sound = .default
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Cancel
    
    func cancelNotification(for goalId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [
                "deadline_\(goalId.uuidString)",
                "followup_\(goalId.uuidString)"
            ]
        )
    }
    
    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Register Actions
    
    func registerCategories() {
        let reinitialize = UNNotificationAction(
            identifier: "REINITIALIZE",
            title: "Set New Deadline",
            options: .foreground
        )
        
        let complete = UNNotificationAction(
            identifier: "COMPLETE",
            title: "Mark Complete",
            options: .destructive
        )
        
        let category = UNNotificationCategory(
            identifier: "GOAL_DEADLINE",
            actions: [reinitialize, complete],
            intentIdentifiers: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
}
