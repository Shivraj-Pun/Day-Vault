import SwiftUI
import PhotosUI
import SwiftData

struct ProfileView: View {
    var vm: ActivityViewModel
    @State private var selectedItem: PhotosPickerItem?
    @State private var profileImage: Image?
    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var showSignOutAlert = false
    @AppStorage("isOnboarded") var isOnboarded: Bool = true
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    profileHeader
                    lifetimeStats
                    achievementsSection
                    workAreasSection
                    settingsSection
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
            .background { AppBackground() }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showSignOutAlert = true }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.subheadline)
                            .foregroundStyle(.red)
                    }
                }
            }
            .alert("Sign Out?", isPresented: $showSignOutAlert) {
                Button("Sign Out", role: .destructive) { signOut() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will clear all your data and return to the welcome screen. You can set up fresh.")
            }
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: 14) {
            PhotosPicker(selection: $selectedItem, matching: .images) {
                Group {
                    if let profileImage {
                        profileImage.resizable().scaledToFill()
                    } else {
                        ZStack {
                            LinearGradient(
                                colors: [Color.appAccent, Color.appAccentSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            let profile = vm.fetchProfile()
                            Text(String((profile?.name.first ?? "?").uppercased()))
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .frame(width: 90, height: 90)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.3), lineWidth: 3))
                .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "camera.circle.fill")
                        .font(.callout)
                        .foregroundStyle(.white, Color.appAccent)
                        .offset(x: 2, y: 2)
                }
            }
            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        profileImage = Image(uiImage: uiImage)
                        if let profile = vm.fetchProfile() {
                            profile.profileImageData = data
                            try? vm.modelContext.save()
                        }
                    }
                }
            }
            
            let profile = vm.fetchProfile()
            
            if isEditingName {
                HStack {
                    TextField("Your name", text: $editedName)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .multilineTextAlignment(.center)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 200)
                    
                    Button {
                        if let p = vm.fetchProfile() {
                            p.name = editedName
                            try? vm.modelContext.save()
                        }
                        isEditingName = false
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.green)
                    }
                }
            } else {
                Text(profile?.name ?? "Student")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .onTapGesture {
                        editedName = profile?.name ?? ""
                        isEditingName = true
                    }
            }
            
            if let joinedDate = profile?.joinedDate {
                Text("Member since \(joinedDate.formatted(.dateTime.month(.wide).year()))")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.tertiary)
            }
            
            StreakBadge(streak: vm.currentStreak)
        }
        .padding(.top, 8)
        .onAppear { loadProfileImage() }
    }
    
    // MARK: - Lifetime Stats
    
    private var lifetimeStats: some View {
        card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Lifetime Stats")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                
                HStack(spacing: 10) {
                    stat(icon: "clock.fill", val: String(format: "%.1f", vm.totalHoursLogged()), label: "Hours", color: .appAccent)
                    stat(icon: "doc.text.fill", val: "\(vm.totalEntryCount())", label: "Entries", color: Color(red: 0.56, green: 0.35, blue: 0.97))
                    stat(icon: "flame.fill", val: "\(vm.longestStreak())", label: "Best Streak", color: Color(red: 1.0, green: 0.62, blue: 0.25))
                }
            }
        }
    }
    
    private func stat(icon: String, val: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(color)
            Text(val)
                .font(.system(.title3, design: .rounded, weight: .bold))
            Text(label)
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    // MARK: - Achievements
    
    private var achievementsSection: some View {
        card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Achievements")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 10) {
                    badge(icon: "star.fill", title: "First Entry", on: vm.totalEntryCount() >= 1, c: .yellow)
                    badge(icon: "flame.fill", title: "7-Day Streak", on: vm.longestStreak() >= 7, c: .orange)
                    badge(icon: "trophy.fill", title: "30 Entries", on: vm.totalEntryCount() >= 30, c: Color(red: 0.56, green: 0.35, blue: 0.97))
                    badge(icon: "bolt.fill", title: "10 Hours", on: vm.totalHoursLogged() >= 10, c: .appAccent)
                    badge(icon: "target", title: "Goal Done", on: !vm.fetchGoals().filter(\.isCompleted).isEmpty, c: Color(red: 0.2, green: 0.78, blue: 0.64))
                    badge(icon: "sparkles", title: "30-Day Streak", on: vm.longestStreak() >= 30, c: Color(red: 0.96, green: 0.42, blue: 0.42))
                }
            }
        }
    }
    
    private func badge(icon: String, title: String, on: Bool, c: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(on ? c : Color(.systemGray4))
            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(on ? .primary : .tertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, minHeight: 56)
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(on ? c.opacity(0.08) : Color(.systemGray6).opacity(0.5))
        )
    }
    
    // MARK: - Work Areas
    
    private var workAreasSection: some View {
        card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Your Work Areas")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                
                let cats = vm.fetchProfile()?.selectedCategories ?? []
                
                if cats.isEmpty {
                    Text("No work areas selected")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(cats) { cat in
                            HStack(spacing: 6) {
                                Text(cat.emoji)
                                    .font(.subheadline)
                                Text(cat.displayName)
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 10)
                            .background(cat.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Settings
    
    private var settingsSection: some View {
        card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Settings")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                
                Button(action: { showSignOutAlert = true }) {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.subheadline)
                            .foregroundStyle(.red)
                        Text("Reset All Data & Sign Out")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.red)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(14)
                    .background(Color(.systemGray6).opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                
                HStack(spacing: 10) {
                    Image(systemName: "info.circle")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Day Vault")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                        Text("Built for Swift Student Challenge 2026")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(Color(.systemGray6).opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
    
    // MARK: - Card Helper
    
    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    // MARK: - Helpers
    
    private func loadProfileImage() {
        if let profile = vm.fetchProfile(),
           let data = profile.profileImageData,
           let uiImage = UIImage(data: data) {
            profileImage = Image(uiImage: uiImage)
        }
    }
    
    private func signOut() {
        let activities = vm.fetchAllActivities()
        for a in activities { vm.modelContext.delete(a) }
        let goals = vm.fetchGoals()
        for g in goals { vm.modelContext.delete(g) }
        if let profile = vm.fetchProfile() { vm.modelContext.delete(profile) }
        try? vm.modelContext.save()
        NotificationManager.shared.cancelAll()
        isOnboarded = false
    }
}
