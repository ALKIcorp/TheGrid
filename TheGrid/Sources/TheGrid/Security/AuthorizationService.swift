import Foundation

struct AuthorizationService {
    static func runWithPrivileges(_ command: String) async throws {
        let script = "do shell script \"\(command)\" with administrator privileges"
        _ = try await ShellRunner.run("/usr/bin/osascript", arguments: ["-e", script])
    }
}
