import Foundation

struct DbConnectionProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var host: String
    var port: Int
    var database: String
    var username: String

    init(id: UUID = UUID(), name: String, host: String, port: Int, database: String, username: String) {
        self.id = id
        self.name = name
        self.host = host
        self.port = port
        self.database = database
        self.username = username
    }
}
