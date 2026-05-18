import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var monitor: StatsMonitor
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Connection Settings")
                .font(.headline)
                .foregroundColor(Color(hex: "c9d1d9"))

            VStack(alignment: .leading, spacing: 12) {
                field(label: "Server URL", placeholder: "https://example.com:8443",
                      text: $monitor.serverURL)
                field(label: "Username", placeholder: "admin",
                      text: $monitor.username)
                secureField(label: "Password", placeholder: "••••••••",
                            text: $monitor.password)
            }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Connect") {
                    monitor.connect()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 420)
        .background(Color(hex: "0d1117"))
    }

    private func field(label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(Color(hex: "8b949e"))
            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
        }
    }

    private func secureField(label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(Color(hex: "8b949e"))
            SecureField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
        }
    }
}
