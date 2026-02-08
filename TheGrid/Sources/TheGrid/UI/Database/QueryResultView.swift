import SwiftUI

struct QueryResultView: View {
    let result: DbQueryResult

    var body: some View {
        if result.columns.isEmpty {
            Text("No results")
                .foregroundStyle(.secondary)
        } else {
            Table(result.rows.indices, id: \.self) {
                ForEach(Array(result.columns.enumerated()), id: \.offset) { index, name in
                    TableColumn(name) { rowIndex in
                        let value = valueAt(rowIndex: rowIndex, columnIndex: index)
                        Text(value)
                            .lineLimit(1)
                    }
                }
            }
            .tableStyle(.inset)
        }
    }

    private func valueAt(rowIndex: Int, columnIndex: Int) -> String {
        guard rowIndex < result.rows.count else { return "" }
        let row = result.rows[rowIndex]
        guard columnIndex < row.count else { return "" }
        return row[columnIndex]
    }
}
