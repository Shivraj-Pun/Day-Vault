//
//  OnboardingView.swift
//  Day Vault
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Binding var isOnboarded: Bool
    @Environment(\.modelContext) private var modelContext
    
    @State private var currentPage = 0
    @State private var userName = ""
    @State private var selectedCategories: Set<ActivityCategory> = []
    @State private var firstGoal = ""
    @State private var goalDeadline = Calendar.current.date(byAdding: .month, value: 1, to: Date())!
    @State private var goalCategory: ActivityCategory? = nil
    @State private var notificationsGranted = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Page content — no TabView swiping, controlled manually
            Group {
                switch currentPage {
                case 0: welcomePage
                case 1: workAreasPage
                case 2: goalSetupPage
                default: EmptyView()
                }
            }
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
            .animation(.spring(response: 0.45, dampingFraction: 0.85), value: currentPage)
            
            // Bottom controls
            VStack(spacing: 18) {
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPage ? Color.appAccent : Color(.systemGray4))
                            .frame(width: i == currentPage ? 24 : 7, height: 7)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                
                // Continue button
                Button(action: handleContinue) {
                    Text(currentPage == 2 ? "Get Started" : "Continue")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            canContinue
                            ? AnyShapeStyle(Color.appGradient)
                            : AnyShapeStyle(Color(.systemGray4).gradient),
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )
                        .foregroundStyle(.white)
                }
                .disabled(!canContinue)
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 36)
        }
        .background { AppBackground() }
    }
    
    // MARK: - Page 1: Welcome — Name is REQUIRED
    
    private var welcomePage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                Spacer().frame(height: 50)
                
                // App icon
                ZStack {
                    Circle()
                        .fill(Color.appAccent.opacity(0.12))
                        .frame(width: 110, height: 110)
                    
                    Image(systemName: "archivebox.fill")
                        .font(.system(size: 46))
                        .foregroundStyle(Color.appGradient)
                }
                
                VStack(spacing: 10) {
                    Text("Day Vault")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    
                    Text("Your effort. Visualized.")
                        .font(.system(.title3, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                
                Text("Journal your daily work, track goals,\nand see where your time really goes.")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                // Name input — REQUIRED
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("What should we call you?")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        Text("*")
                            .foregroundStyle(.red)
                    }
                    
                    TextField("Enter your name", text: $userName)
                        .font(.system(.body, design: .rounded))
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(.systemGray6))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    userName.trimmingCharacters(in: .whitespaces).isEmpty
                                    ? Color(.systemGray4)
                                    : Color.appAccent.opacity(0.5),
                                    lineWidth: 1
                                )
                        )
                    
                    if userName.trimmingCharacters(in: .whitespaces).isEmpty {
                        Text("Name is required to continue")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.red.opacity(0.7))
                    }
                }
                .padding(.horizontal, 28)
                
                Spacer().frame(height: 60)
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }
    
    // MARK: - Page 2: Work Areas
    
    private var workAreasPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                Spacer().frame(height: 20)
                
                VStack(spacing: 8) {
                    Text("Hi, \(userName)! 👋")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                    
                    Text("What are you working on?\nSelect the areas that matter to you.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 28)
                
                // Category grid
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(ActivityCategory.allCases) { category in
                        CategorySelectCard(
                            category: category,
                            isSelected: selectedCategories.contains(category)
                        ) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                if selectedCategories.contains(category) {
                                    selectedCategories.remove(category)
                                } else {
                                    selectedCategories.insert(category)
                                }
                            }
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Text("\(selectedCategories.count) selected")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                
                Spacer().frame(height: 60)
            }
        }
    }
    
    // MARK: - Page 3: Goal Setup
    
    private var goalSetupPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                Spacer().frame(height: 20)
                
                VStack(spacing: 8) {
                    Text("Set your first goal")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                    
                    Text("What do you want to accomplish?\nWe'll nudge you when it's due.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 28)
                
                VStack(alignment: .leading, spacing: 16) {
                    // Goal title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Goal (optional)")
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        TextField("e.g., Complete iOS project", text: $firstGoal)
                            .font(.system(.body, design: .rounded))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(.systemGray6))
                            )
                    }
                    
                    // Category
                    if !selectedCategories.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category")
                                .font(.system(.caption, design: .rounded, weight: .medium))
                                .foregroundStyle(.secondary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(Array(selectedCategories).sorted(by: { $0.rawValue < $1.rawValue})) { cat in
                                        CategoryPill(category: cat, isSelected: goalCategory == cat) {
                                            withAnimation(.spring(response: 0.3)) {
                                                goalCategory = goalCategory == cat ? nil : cat
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // Deadline
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Deadline")
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                        
                        DatePicker("", selection: $goalDeadline, in: Date()..., displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                    }
                }
                .padding(.horizontal, 28)
                
                // Notification info
                VStack(spacing: 8) {
                    Image(systemName: "bell.badge.fill")
                        .font(.title3)
                        .foregroundStyle(Color(red: 1.0, green: 0.62, blue: 0.25))
                    
                    Text("We'll send gentle nudges\nwhen your deadline arrives.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 8)
                
                Spacer().frame(height: 80)
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }
    
    // MARK: - Logic
    
    private var canContinue: Bool {
        switch currentPage {
        case 0: return !userName.trimmingCharacters(in: .whitespaces).isEmpty
        case 1: return !selectedCategories.isEmpty
        case 2: return true
        default: return false
        }
    }
    
    private func handleContinue() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        switch currentPage {
        case 0, 1:
            withAnimation {
                currentPage += 1
            }
        case 2:
            finishOnboarding()
        default:
            break
        }
    }
    
    private func finishOnboarding() {
        let profile = UserProfile(name: userName.trimmingCharacters(in: .whitespaces), selectedCategories: Array(selectedCategories))
        modelContext.insert(profile)
        
        if !firstGoal.trimmingCharacters(in: .whitespaces).isEmpty {
            let goal = Goal(title: firstGoal, category: goalCategory, deadline: goalDeadline)
            modelContext.insert(goal)
            NotificationManager.shared.scheduleDeadlineNudge(for: goal.id, title: goal.title, deadline: goalDeadline)
        }
        
        try? modelContext.save()
        
        NotificationManager.shared.requestPermission { granted in
            notificationsGranted = granted
            if granted {
                NotificationManager.shared.scheduleDailyReminder()
            }
        }
        
        withAnimation(.easeInOut(duration: 0.5)) {
            isOnboarded = true
        }
    }
}

// MARK: - Supporting Views

struct CategorySelectCard: View {
    let category: ActivityCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(category.emoji)
                    .font(.system(size: 26))
                
                Text(category.displayName)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? category.color.opacity(0.12) : Color(.systemGray6).opacity(0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? category.color.opacity(0.5) : Color.clear, lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

struct CategoryPill: View {
    let category: ActivityCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(category.emoji)
                    .font(.caption)
                Text(category.displayName)
                    .font(.system(.caption, design: .rounded, weight: .medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(isSelected ? category.color.opacity(0.15) : Color(.systemGray6))
            )
            .overlay(
                Capsule().strokeBorder(isSelected ? category.color.opacity(0.4) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
