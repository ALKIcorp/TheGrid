import Foundation

struct HttpProbe {
    func probePorts(_ ports: [PortInfo]) async -> [PortInfo] {
        await withTaskGroup(of: PortInfo.self) { group in
            for port in ports {
                group.addTask {
                    await probe(port)
                }
            }

            var results: [PortInfo] = []
            for await item in group {
                results.append(item)
            }
            return results
        }
    }

    private func probe(_ port: PortInfo) async -> PortInfo {
        guard port.protocolName.uppercased().contains("TCP") else { return port }

        let host = "localhost"
        let httpURL = URL(string: "http://\(host):\(port.port)")
        let httpsURL = URL(string: "https://\(host):\(port.port)")

        if let httpURL, await isReachable(url: httpURL) {
            var updated = port
            updated.detectedURL = httpURL
            updated.urlStatus = .http
            return updated
        }

        if let httpsURL, await isReachable(url: httpsURL) {
            var updated = port
            updated.detectedURL = httpsURL
            updated.urlStatus = .https
            return updated
        }

        return port
    }

    private func isReachable(url: URL) async -> Bool {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 0.4

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse {
                return (100...599).contains(httpResponse.statusCode)
            }
            return false
        } catch {
            return false
        }
    }
}
