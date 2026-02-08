import Foundation

struct DbSchema: Identifiable, Hashable {
    let id: String
    let name: String
}

struct DbTable: Identifiable, Hashable {
    let id: String
    let name: String
    let schema: String
}

struct DbColumn: Identifiable, Hashable {
    let id: String
    let name: String
    let dataType: String
    let isNullable: Bool
}

struct DbRow: Identifiable, Hashable {
    let id: UUID
    let values: [String: String]

    init(values: [String: String]) {
        self.id = UUID()
        self.values = values
    }
}

struct DbQueryResult {
    let columns: [String]
    let rows: [[String]]
}
