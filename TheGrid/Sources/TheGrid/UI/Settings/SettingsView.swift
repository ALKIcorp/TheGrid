import SwiftUI

struct SettingsView: View {
    @AppStorage("refreshInterval") private var refreshInterval: Double = 3.0
    @AppStorage("autoRefreshEnabled") private var autoRefreshEnabled: Bool = true

    var body: some View {
        Form {
            Section("Ports") {
                Toggle("Auto Refresh", isOn: $autoRefreshEnabled)
                HStack {
                    Text("Auto Refresh Interval")
                    Spacer()
                    Text("\(refreshInterval, specifier: "%.0f")s")
                }
                Slider(value: $refreshInterval, in: 1...10, step: 1)
            }
        }
        .padding()
    }
}
