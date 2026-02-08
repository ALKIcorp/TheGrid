import Foundation

final class TimestampFormatter {
    static let shared = TimestampFormatter()

    private let formatter: DateFormatter

    private init() {
        formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
    }

    func string(from date: Date) -> String {
        formatter.string(from: date)
    }
}
