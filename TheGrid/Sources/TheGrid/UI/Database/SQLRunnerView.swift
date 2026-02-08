import SwiftUI

struct SQLRunnerView: View {
    @Binding var sqlText: String
    let onRun: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SQL Runner")
                .font(.headline)

            TextEditor(text: $sqlText)
                .font(.system(.body, design: .monospaced))
                .frame(minHeight: 120)
                .border(Color.secondary.opacity(0.3))

            HStack {
                Spacer()
                Button("Run") { onRun() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
    }
}
