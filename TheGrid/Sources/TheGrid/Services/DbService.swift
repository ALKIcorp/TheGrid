import Foundation

actor DbService {
    private var psqlPath: String? = nil

    func locatePsql() async throws -> String {
        if let psqlPath { return psqlPath }
        let result = try await ShellRunner.run("/usr/bin/which", arguments: ["psql"])
        let path = result.output.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !path.isEmpty else {
            throw NSError(domain: "DbService", code: 1, userInfo: [NSLocalizedDescriptionKey: "psql not found in PATH"]) 
        }
        self.psqlPath = path
        return path
    }

    func listDatabases(profile: DbConnectionProfile, password: String) async throws -> [String] {
        let sql = "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname;"
        let result = try await runQuery(profile: profile, password: password, sql: sql)
        return result.rows.map { $0.first ?? "" }.filter { !$0.isEmpty }
    }

    func listSchemas(profile: DbConnectionProfile, password: String) async throws -> [DbSchema] {
        let sql = "SELECT schema_name FROM information_schema.schemata ORDER BY schema_name;"
        let result = try await runQuery(profile: profile, password: password, sql: sql)
        return result.rows.map { row in
            let name = row.first ?? ""
            return DbSchema(id: name, name: name)
        }.filter { !$0.name.isEmpty }
    }

    func listTables(profile: DbConnectionProfile, password: String, schema: String) async throws -> [DbTable] {
        let sql = "SELECT table_name FROM information_schema.tables WHERE table_schema = '\(schema)' ORDER BY table_name;"
        let result = try await runQuery(profile: profile, password: password, sql: sql)
        return result.rows.map { row in
            let name = row.first ?? ""
            return DbTable(id: "\(schema).\(name)", name: name, schema: schema)
        }.filter { !$0.name.isEmpty }
    }

    func listColumns(profile: DbConnectionProfile, password: String, schema: String, table: String) async throws -> [DbColumn] {
        let sql = "SELECT column_name, data_type, is_nullable FROM information_schema.columns WHERE table_schema = '\(schema)' AND table_name = '\(table)' ORDER BY ordinal_position;"
        let result = try await runQuery(profile: profile, password: password, sql: sql)
        return result.rows.map { row in
            let name = row.count > 0 ? row[0] : ""
            let type = row.count > 1 ? row[1] : ""
            let nullable = row.count > 2 ? row[2].lowercased() == "yes" : false
            return DbColumn(id: "\(schema).\(table).\(name)", name: name, dataType: type, isNullable: nullable)
        }.filter { !$0.name.isEmpty }
    }

    func fetchRows(profile: DbConnectionProfile, password: String, schema: String, table: String, limit: Int = 200) async throws -> DbQueryResult {
        let sql = "SELECT * FROM \"\(schema)\".\"\(table)\" LIMIT \(limit);"
        return try await runQuery(profile: profile, password: password, sql: sql)
    }

    func runRawSQL(profile: DbConnectionProfile, password: String, sql: String) async throws -> DbQueryResult {
        return try await runQuery(profile: profile, password: password, sql: sql)
    }

    private func runQuery(profile: DbConnectionProfile, password: String, sql: String) async throws -> DbQueryResult {
        let psql = try await locatePsql()
        let args = [
            "-h", profile.host,
            "-p", String(profile.port),
            "-U", profile.username,
            "-d", profile.database,
            "-A",
            "-F", "\t",
            "-c", sql
        ]

        let env = ["PGPASSWORD": password]
        let result = try await ShellRunner.run(psql, arguments: args, environment: env)
        if result.exitCode != 0 {
            throw NSError(domain: "DbService", code: Int(result.exitCode), userInfo: [NSLocalizedDescriptionKey: result.error])
        }

        return parsePsqlOutput(result.output)
    }

    private func parsePsqlOutput(_ output: String) -> DbQueryResult {
        // psql outputs a header line, rows, and a row count line.
        let lines = output.split(separator: "\n").map { String($0) }
        guard let headerLine = lines.first else {
            return DbQueryResult(columns: [], rows: [])
        }

        let columns = headerLine.split(separator: "\t").map { String($0) }
        var rows: [[String]] = []

        for line in lines.dropFirst() {
            if line.hasPrefix("(") && line.contains("rows") { continue }
            let values = line.split(separator: "\t", omittingEmptySubsequences: false).map { String($0) }
            rows.append(values)
        }

        return DbQueryResult(columns: columns, rows: rows)
    }
}
