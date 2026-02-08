import Foundation

struct PortScanner {
    private let parser = LsofParser()

    func scan() async throws -> [PortInfo] {
        async let tcp = ShellRunner.run("/usr/sbin/lsof", arguments: ["-nP", "-iTCP", "-sTCP:LISTEN"])
        async let udp = ShellRunner.run("/usr/sbin/lsof", arguments: ["-nP", "-iUDP"])

        let results = try await [tcp, udp]
        var ports: [PortInfo] = []

        for result in results {
            ports.append(contentsOf: parser.parse(result.output))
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
