import SwiftUI

struct QueryResultView: View {
    let result: DbQueryResult

    var body: some View {
        Group {
            if result.columns.isEmpty {
                Text("No results")
                    .foregroundStyle(.secondary)
            } else {
                QueryResultTableView(result: result)
            }
        }
    }
}

private struct QueryResultTableView: View {
    let result: DbQueryResult

    private struct ColumnItem: Identifiable {
        let id: Int
        let name: String
    }

    private struct RowItem: Identifiable {
        let id: Int
        let row: [String]
    }

    private var columnItems: [ColumnItem] {
        result.columns.enumerated().map { ColumnItem(id: $0.offset, name: $0.element) }
    }

    private var rowItems: [RowItem] {
        result.rows.enumerated().map { RowItem(id: $0.offset, row: $0.element) }
    }

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            VStack(alignment: .leading, spacing: 6) {
                headerRow

                ForEach(rowItems) { rowItem in
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(columnItems) { column in
                            cellText(valueAt(rowItem: rowItem, columnIndex: column.id))
                        }
                    }
                }
            }
            .padding(8)
        }
    }

    private func valueAt(rowItem: RowItem, columnIndex: Int) -> String {
        let row = rowItem.row
        guard columnIndex < row.count else { return "" }
        return row[columnIndex]
    }

    private var headerRow: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(columnItems) { column in
                Text(column.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 120, alignment: .leading)
            }
        }
    }

    private func cellText(_ value: String) -> some View {
        Text(value)
            .lineLimit(1)
            .frame(minWidth: 120, alignment: .leading)
    }
}
