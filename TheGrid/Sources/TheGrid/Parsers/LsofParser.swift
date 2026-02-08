import Foundation

struct LsofParser {
    func parse(_ output: String) -> [PortInfo] {
        let lines = output.split(separator: "\n")
        var results: [PortInfo] = []

        for line in lines {
            if line.hasPrefix("COMMAND") { continue }
            let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
            if parts.count < 9 { continue }

            let command = String(parts[0])
            let pid = Int(parts[1]) ?? -1
            let user = String(parts[2])
            let nameStartIndex = 8
            let nameField = parts[nameStartIndex...].joined(separator: " ")

            guard pid > 0 else { continue }

            if let parsed = parseNameField(nameField, command: command, pid: pid, user: user) {
                results.append(parsed)
            }
        }

        return results
    }

    private func parseNameField(_ nameField: String, command: String, pid: Int, user: String) -> PortInfo? {
        // Example: "TCP 127.0.0.1:5432 (LISTEN)"
        // Example: "UDP *:5353"
        let parts = nameField.split(separator: " ")
        guard parts.count >= 2 else { return nil }

        let proto = String(parts[0])
        let addressPart = String(parts[1])

        guard let port = extractPort(from: addressPart) else { return nil }
        let localAddress = extractAddress(from: addressPart)

        return PortInfo(
            pid: pid,
            processName: command,
            user: user,
            protocolName: proto,
            localAddress: localAddress,
            port: port
        )
    }

    private func extractPort(from addressPart: String) -> Int? {
        if let colonIndex = addressPart.lastIndex(of: ":") {
            let portString = String(addressPart[addressPart.index(after: colonIndex)...])
            return Int(portString)
        }
        return nil
    }

    private func extractAddress(from addressPart: String) -> String {
        if let colonIndex = addressPart.lastIndex(of: ":") {
            return String(addressPart[..<colonIndex])
        }
        return addressPart
    }
}
