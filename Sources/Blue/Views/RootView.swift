import SwiftUI

/// The root view: shows onboarding/settings if Green is not yet configured,
/// otherwise drops straight into the chat.
struct RootView: View {
    @StateObject private var settings = AppSettings.shared
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            if settings.isConfigured {
                ChatView()
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button {
                                showSettings = true
                            } label: {
                                Image(systemName: "gearshape")
                            }
                        }
                    }
            } else {
                SettingsView(isInitialSetup: true)
            }
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                SettingsView(isInitialSetup: false)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") { showSettings = false }
                        }
                    }
            }
        }
        .environmentObject(settings)
    }
}
