import Foundation

@MainActor
enum PortKiller {
    static func kill(port: PortInfo) async {
        do {
            try await AuthorizationService.runWithPrivileges("/bin/kill -TERM \(port.pid)")
        } catch {
            do {
                try await AuthorizationService.runWithPrivileges("/bin/kill -KILL \(port.pid)")
            } catch {
                // Intentionally silent for now; UI can be added later.
            }
        }
    }
}
