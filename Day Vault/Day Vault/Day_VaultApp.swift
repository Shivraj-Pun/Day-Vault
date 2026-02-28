//
//  Day_VaultApp.swift
//  Day Vault
//

import SwiftUI
import SwiftData

@main
struct DayVaultApp: App {
    var body: some Scene {
        WindowGroup {
            AppEntryView()
        }
        .modelContainer(for: [Activity.self, Goal.self, UserProfile.self])
    }
    
    init() {
        NotificationManager.shared.registerCategories()
    }
}
