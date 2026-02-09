import Foundation
import SwiftUI
import Combine

@MainActor
final class PortsViewModel: ObservableObject {
    @Published private(set) var ports: [PortInfo] = []
    @Published private(set) var lastSync: Date? = nil
    @Published var isRefreshing = false
    @AppStorage("autoRefreshEnabled") var autoRefreshEnabled: Bool = true
    @AppStorage("refreshInterval") var refreshInterval: Double = 3.0
    @Published var filterText: String = ""
    @Published var errorMessage: String?

    private let scanner: PortScanner
    private let httpProbe: HttpProbe
    private var timerCancellable: AnyCancellable?

    init(scanner: PortScanner = PortScanner(), httpProbe: HttpProbe = HttpProbe()) {
        self.scanner = scanner
        self.httpProbe = httpProbe
        startAutoRefresh()
    }

    func startAutoRefresh() {
        timerCancellable?.cancel()
        guard autoRefreshEnabled else { return }
        timerCancellable = Timer.publish(every: refreshInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                Task { await self.refresh() }
            }
    }

    func refresh() async {
        if isRefreshing { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            var scanned = try await scanner.scan()
            scanned.sort { $0.port < $1.port }

            let probed = await httpProbe.probePorts(scanned)
            self.ports = probed
            self.lastSync = Date()
            self.errorMessage = nil // Clear error on success
        } catch {
            self.ports = []
            self.lastSync = Date()
            if let psError = error as? PortScannerError {
                self.errorMessage = psError.localizedDescription
                print("PortScannerError: \(psError.localizedDescription)")
            } else {
                self.errorMessage = "An unexpected error occurred: \(error.localizedDescription)"
                print("Unexpected error: \(error.localizedDescription)")
            }
        }
    }

    func filteredPorts() -> [PortInfo] {
        let query = filterText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return ports }
        return ports.filter { port in
            port.processName.lowercased().contains(query)
            || port.user.lowercased().contains(query)
            || String(port.port).contains(query)
            || port.protocolName.lowercased().contains(query)
            || port.localAddress.lowercased().contains(query)
        }
    }
}
