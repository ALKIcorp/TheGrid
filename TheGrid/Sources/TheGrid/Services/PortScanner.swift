import Foundation

enum PortScannerError: LocalizedError {
    case lsofFailed(command: String, arguments: [String], errorOutput: String)
    case noPortsFoundOrPermissionsError

    var errorDescription: String? {
        switch self {
        case let .lsofFailed(command, arguments, errorOutput):
            return "lsof command failed: \(command) \(arguments.joined(separator: " ")). Error: \(errorOutput)"
        case .noPortsFoundOrPermissionsError:
            return "No open ports were found. This may be due to a permissions issue. Try running the app from a terminal with 'sudo', or grant Full Disk Access to your terminal application in System Settings."
        }
    }
}

struct PortScanner {
    private let parser = LsofParser()

    func scan() async throws -> [PortInfo] {
        let tcpCommand = "/usr/sbin/lsof"
        let tcpArguments = ["-nP", "-iTCP", "-sTCP:LISTEN"]
        let udpCommand = "/usr/sbin/lsof"
        let udpArguments = ["-nP", "-iUDP"]

        async let tcpResult = ShellRunner.run(tcpCommand, arguments: tcpArguments)
        async let udpResult = ShellRunner.run(udpCommand, arguments: udpArguments)

        let resultsWithContext = try await [
            (tcpResult, tcpCommand, tcpArguments),
            (udpResult, udpCommand, udpArguments)
        ]

        var ports: [PortInfo] = []
        var combinedOutput = ""

        for (result, command, arguments) in resultsWithContext {
            if result.exitCode != 0 {
                throw PortScannerError.lsofFailed(command: command, arguments: arguments, errorOutput: result.error)
            }
            ports.append(contentsOf: parser.parse(result.output))
            combinedOutput += result.output
        }

        // Deduplicate
        var seen = Set<String>()
        let unique = ports.filter { port in
            if seen.contains(port.id) { return false }
            seen.insert(port.id)
            return true
        }

        return unique
    }
}

