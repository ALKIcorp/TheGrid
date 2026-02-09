import Foundation

struct LsofParser {
    func parse(_ output: String) -> [PortInfo] {
        let lines = output.split(separator: "\n")
        var results: [PortInfo] = []

        for line in lines {
            if line.hasPrefix("COMMAND") { continue }

            // Split by space, keeping empty subsequences for alignment, then filter
            let rawParts = line.split(separator: " ", omittingEmptySubsequences: false)
            let parts = rawParts.filter { !$0.isEmpty } // Remove empty strings from splitting

            // Based on observed lsof output:
            // 0: COMMAND, 1: PID, 2: USER, 3: FD, 4: TYPE, 5: DEVICE, 6: SIZE/OFF, 7: PROTOCOL, 8: ADDRESS:PORT, [9: (LISTEN)]
            // We need at least 9 parts to reliably get Protocol and Address:Port
            guard parts.count >= 9 else {
                // This line might be malformed or not contain port info, skip it
                continue
            }

            let command = String(parts[0])
            let pid = Int(parts[1]) ?? -1
            let user = String(parts[2])
            let protocolName = String(parts[7]) // The actual protocol (e.g., TCP, UDP)
            let addressPart = String(parts[8])  // The actual address:port (e.g., *:5432)

            guard pid > 0 else { continue } // Skip if PID is invalid

            guard let port = LsofParser.extractPort(from: addressPart) else { continue }
            let localAddress = LsofParser.extractAddress(from: addressPart)

            let portInfo = PortInfo(
                pid: pid,
                processName: command,
                user: user,
                protocolName: protocolName,
                localAddress: localAddress,
                port: port
            )
            results.append(portInfo)
        }

        return results
    }

    static func extractPort(from addressPart: String) -> Int? {
        if let colonIndex = addressPart.lastIndex(of: ":") {
            let portString = String(addressPart[addressPart.index(after: colonIndex)...])
            return Int(portString)
        }
        return nil
    }

    static func extractAddress(from addressPart: String) -> String {
        if let colonIndex = addressPart.lastIndex(of: ":") {
            return String(addressPart[..<colonIndex])
        }
        return addressPart
    }
}
