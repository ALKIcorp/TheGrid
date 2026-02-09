import Foundation

struct ShellRunner {
    struct ShellResult: Equatable {
        let output: String
        let error: String
        let exitCode: Int32
    }

    static func run(_ command: String, arguments: [String] = [], environment: [String: String] = [:]) async throws -> ShellResult {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: command)
        process.arguments = arguments
        if !environment.isEmpty {
            process.environment = environment.merging(ProcessInfo.processInfo.environment) { current, _ in current }
        }

        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        try process.run()
        process.waitUntilExit()

        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

        return ShellResult(
            output: String(decoding: outputData, as: UTF8.self),
            error: String(decoding: errorData, as: UTF8.self),
            exitCode: process.terminationStatus
        )
    }
}
