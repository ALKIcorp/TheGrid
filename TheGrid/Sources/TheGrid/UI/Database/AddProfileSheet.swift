import SwiftUI

struct AddProfileSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = "Local Postgres"
    @State private var host: String = "localhost"
    @State private var port: String = "5432"
    @State private var database: String = "postgres"
    @State private var username: String = "postgres"
    @State private var password: String = ""

    let onSave: (DbConnectionProfile, String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Connection")
                .font(.title2)
                .bold()

            Form {
                TextField("Name", text: $name)
                TextField("Host", text: $host)
                TextField("Port", text: $port)
                TextField("Database", text: $database)
                TextField("Username", text: $username)
                SecureField("Password", text: $password)
            }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Save") {
                    let profile = DbConnectionProfile(
                        name: name,
                        host: host,
                        port: Int(port) ?? 5432,
                        database: database,
                        username: username
                    )
                    onSave(profile, password)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 420)
    }
}
