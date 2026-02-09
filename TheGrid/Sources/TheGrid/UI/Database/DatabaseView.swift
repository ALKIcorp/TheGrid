import SwiftUI

struct DatabaseView: View {
    @StateObject private var viewModel = DatabaseViewModel()
    @State private var showingAddProfile = false
    @State private var selectedSchema: DbSchema? = nil
    @State private var selectedTable: DbTable? = nil

    var body: some View {
        HSplitView {
            sidebar
            detail
        }
        .onChange(of: viewModel.selectedProfile) { _, profile in
            if let profile {
                Task { await viewModel.connect(profile: profile) }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Connect") {
                    if let profile = viewModel.selectedProfile {
                        Task { await viewModel.connect(profile: profile) }
                    }
                }
                Button("Add Profile") {
                    showingAddProfile = true
                }
            }
        }
        .sheet(isPresented: $showingAddProfile) {
            AddProfileSheet { profile, password in
                viewModel.addProfile(profile, password: password)
            }
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            List(selection: $viewModel.selectedProfile) {
                Section("Profiles") {
                    ForEach(viewModel.profiles) { profile in
                        Text(profile.name)
                            .tag(profile as DbConnectionProfile?)
                    }
                }

                Section("Schemas") {
                    ForEach(viewModel.schemas) { schema in
                        Text(schema.name)
                            .onTapGesture {
                                selectedSchema = schema
                                Task { await viewModel.loadTables(schema: schema.name) }
                            }
                    }
                }

                Section("Tables") {
                    ForEach(viewModel.tables) { table in
                        Text(table.name)
                            .onTapGesture {
                                selectedTable = table
                                Task {
                                    await viewModel.loadColumns(schema: table.schema, table: table.name)
                                    await viewModel.loadRows(schema: table.schema, table: table.name)
                                }
                            }
                    }
                }
            }
            .listStyle(.sidebar)

            Text(viewModel.statusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(8)
        }
        .frame(minWidth: 240, idealWidth: 260)
    }

    private var detail: some View {
        VStack(spacing: 0) {
            if let result = viewModel.queryResult {
                QueryResultView(result: result)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Text("Select a table or run a query")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            Divider()

            SQLRunnerView(sqlText: $viewModel.sqlText) {
                Task { await viewModel.runSQL() }
            }
        }
        .frame(minWidth: 520)
    }
}
