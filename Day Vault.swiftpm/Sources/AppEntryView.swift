import SwiftUI
import SwiftData

struct AppEntryView: View {
    @AppStorage("isOnboarded") var isOnboarded: Bool = false
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Group {
            if isOnboarded {
                RootView()
            } else {
                OnboardingView(isOnboarded: $isOnboarded)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isOnboarded)
    }
}
