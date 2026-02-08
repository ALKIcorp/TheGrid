import Foundation
import SwiftUI

@MainActor
final class DatabaseViewModel: ObservableObject {
    @Published var profiles: [DbConnectionProfile] = []
    @Published var selectedProfile: DbConnectionProfile? = nil
    @Published var databases: [String] = []
    @Published var schemas: [DbSchema] = []
    @Published var tables: [DbTable] = []
    @Published var columns: [DbColumn] = []
    @Published var queryResult: DbQueryResult? = nil
    @Published var sqlText: String = ""
    @Published var statusMessage: String = ""

    private let dbService = DbService()
    private let profilesKey = "DbProfiles"

    init() {
        loadProfiles()
    }

    func addProfile(_ profile: DbConnectionProfile, password: String) {
        profiles.append(profile)
        saveProfiles()
        do {
            try KeychainService.savePassword(password, account: profile.id.uuidString)
        } catch {
            statusMessage = "Failed to save password"
        }
        selectedProfile = profile
    }

    func removeProfile(_ profile: DbConnectionProfile) {
        profiles.removeAll { $0.id == profile.id }
        saveProfiles()
    }

    func connect(profile: DbConnectionProfile) async {
        selectedProfile = profile
        statusMessage = "Connecting..."

        guard let password = try? KeychainService.loadPassword(account: profile.id.uuidString) else {
            statusMessage = "Missing password for profile"
            return
        }

        do {
            databases = try await dbService.listDatabases(profile: profile, password: password)
            schemas = try await dbService.listSchemas(profile: profile, password: password)
            statusMessage = "Connected"
        } catch {
            statusMessage = "Connection failed"
        }
    }

    func loadTables(schema: String) async {
        guard let profile = selectedProfile else { return }
        guard let password = try? KeychainService.loadPassword(account: profile.id.uuidString) else { return }

        do {
            tables = try await dbService.listTables(profile: profile, password: password, schema: schema)
        } catch {
            statusMessage = "Failed to load tables"
        }
    }

    func loadColumns(schema: String, table: String) async {
        guard let profile = selectedProfile else { return }
        guard let password = try? KeychainService.loadPassword(account: profile.id.uuidString) else { return }

        do {
            columns = try await dbService.listColumns(profile: profile, password: password, schema: schema, table: table)
        } catch {
            statusMessage = "Failed to load columns"
        }
    }

    func loadRows(schema: String, table: String) async {
        guard let profile = selectedProfile else { return }
        guard let password = try? KeychainService.loadPassword(account: profile.id.uuidString) else { return }

        do {
            queryResult = try await dbService.fetchRows(profile: profile, password: password, schema: schema, table: table)
        } catch {
            statusMessage = "Failed to load rows"
        }
    }

    func runSQL() async {
        guard let profile = selectedProfile else { return }
        guard let password = try? KeychainService.loadPassword(account: profile.id.uuidString) else { return }

        do {
            queryResult = try await dbService.runRawSQL(profile: profile, password: password, sql: sqlText)
            statusMessage = "Query completed"
        } catch {
            statusMessage = "Query failed"
        }
    }

    private func loadProfiles() {
        let data = UserDefaults.standard.data(forKey: profilesKey)
        if let data, let decoded = try? JSONDecoder().decode([DbConnectionProfile].self, from: data) {
            self.profiles = decoded
        }
        if selectedProfile == nil {
            selectedProfile = profiles.first
        }
    }

    private func saveProfiles() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: profilesKey)
        }
    }
}
