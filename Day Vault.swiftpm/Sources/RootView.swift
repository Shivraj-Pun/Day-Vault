import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var vm: ActivityViewModel?
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if let vm = vm {
                TabView(selection: $selectedTab) {
                    JournalView(vm: vm)
                        .tabItem {
                            Label("Journal", systemImage: "book.closed.fill")
                        }
                        .tag(0)
                    
                    VaultView(vm: vm)
                        .tabItem {
                            Label("Vault", systemImage: "chart.bar.fill")
                        }
                        .tag(1)
                        .badge(vm.overdueGoals.count > 0 ? vm.overdueGoals.count : 0)
                    
                    ProfileView(vm: vm)
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle.fill")
                        }
                        .tag(2)
                }
                .tint(.appAccent)
            } else {
                ProgressView()
                    .onAppear {
                        vm = ActivityViewModel(modelContext: modelContext)
                    }
            }
        }
    }
}
