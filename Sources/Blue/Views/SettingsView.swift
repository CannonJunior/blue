import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    let isInitialSetup: Bool

    @State private var testStatus: TestStatus = .idle
    @State private var healthAuthorized = false

    enum TestStatus {
        case idle, testing, success(String), failure(String)
    }

    var body: some View {
        Form {
            if isInitialSetup {
                onboardingHeader
            }

            serverSection
            authSection
            healthSection

            if !isInitialSetup {
                diagnosticsSection
            }
        }
        .navigationTitle(isInitialSetup ? "Connect to Green" : "Settings")
    }

    // MARK: - Sections

    private var onboardingHeader: some View {
        Section {
            VStack(spacing: 12) {
                Image(systemName: "antenna.radiowaves.left.and.right.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.blue)
                Text("Connect Blue to Green")
                    .font(.title2.bold())
                Text("Enter the URL of your Green server and the mobile token from config.yml.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .listRowBackground(Color.clear)
    }

    private var serverSection: some View {
        Section {
            LabeledContent("Server URL") {
                TextField("http://100.x.x.x:9002", text: $settings.serverURL)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
        } header: {
            Text("Server")
        } footer: {
            Text("Use your Tailscale IP or Cloudflare Tunnel URL.")
        }
    }

    private var authSection: some View {
        Section("Authentication") {
            LabeledContent("Token") {
                SecureField("mobile.token from config.yml", text: $settings.authToken)
                    .multilineTextAlignment(.trailing)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
        }
    }

    private var healthSection: some View {
        Section {
            if HealthKitManager.shared.isAvailable {
                Button("Grant HealthKit Access") {
                    Task {
                        try? await HealthKitManager.shared.requestAuthorization()
                        healthAuthorized = true
                    }
                }
            } else {
                Label("HealthKit not available on this device.", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Health")
        } footer: {
            Text("Required for /morning to include sleep and HRV data.")
        }
    }

    private var diagnosticsSection: some View {
        Section("Diagnostics") {
            Button {
                Task { await testConnection() }
            } label: {
                HStack {
                    Text("Test Connection")
                    Spacer()
                    testStatusView
                }
            }
            .disabled(testStatus == .testing || !settings.isConfigured)
        }
    }

    @ViewBuilder
    private var testStatusView: some View {
        switch testStatus {
        case .idle:
            EmptyView()
        case .testing:
            ProgressView()
        case .success:
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
        case .failure:
            Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
        }
    }

    // MARK: - Actions

    private func testConnection() async {
        testStatus = .testing
        let client = GreenClient(settings: settings)
        do {
            let messages = try await client.send(command: "/help")
            testStatus = .success(messages.first ?? "Connected")
        } catch {
            testStatus = .failure(error.localizedDescription)
        }
    }
}

// Make TestStatus Equatable for the disabled modifier
extension SettingsView.TestStatus: Equatable {
    static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.testing, .testing): return true
        case (.success(let a), .success(let b)): return a == b
        case (.failure(let a), .failure(let b)): return a == b
        default: return false
        }
    }
}
