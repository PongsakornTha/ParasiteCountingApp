import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        Form {
            Section("Feedback") {
                Toggle("Haptics", isOn: $viewModel.hapticsEnabled)
                Toggle("Sound", isOn: $viewModel.soundEnabled)
            }

            Section("About") {
                LabeledContent("App", value: "ParasiteCountingApp")
                LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(AppViewModel())
    }
}

