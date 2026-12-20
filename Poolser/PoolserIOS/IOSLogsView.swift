import SwiftUI
import PoolserKit

struct IOSLogsView: View {
    @ObservedObject private var store = LogStore.shared
    @State private var selectedLevel: LogLevel?

    var body: some View {
        let entries = store.entries.reversed().filter { selectedLevel == nil || $0.level == selectedLevel }
        let apiKey = AppSettings.shared.infuraAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)

        List {
            Picker("Level", selection: $selectedLevel) {
                Text("All").tag(nil as LogLevel?)
                ForEach(LogLevel.allCases, id: \.self) { level in
                    Text(title(for: level)).tag(level as LogLevel?)
                }
            }
            .pickerStyle(.menu)

            Section {
                if entries.isEmpty {
                    ContentUnavailableView(
                        store.entries.isEmpty ? "No logs yet" : "No matching logs",
                        systemImage: "list.bullet.rectangle"
                    )
                } else {
                    ForEach(entries) { entry in
                        let time = entry.timestamp.formatted(.dateTime.hour().minute().second().secondFraction(.fractional(3)))
                        let message = apiKey.isEmpty ? entry.message
                            : entry.message.replacingOccurrences(of: apiKey, with: "[redacted]")
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(Text(title(for: entry.level))) · \(time)")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                            Text(verbatim: message)
                                .font(.system(.footnote, design: .monospaced))
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Logs")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func title(for level: LogLevel) -> LocalizedStringKey {
        switch level {
        case .info: "Info"
        case .request: "Request"
        case .response: "Response"
        case .error: "Error"
        }
    }
}
