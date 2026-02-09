import SwiftUI
import AppKit

struct PortsView: View {
    @StateObject private var viewModel = PortsViewModel()
    @State private var selectedPort: PortInfo.ID? = nil

    var body: some View {
        VStack(spacing: 0) {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
                    .padding(.top, 5)
            }
            header
            Divider()
            table
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button(action: { Task { await viewModel.refresh() } }) {
                    Image(systemName: "arrow.clockwise")
                }
                .help("Refresh")

                Toggle(isOn: $viewModel.autoRefreshEnabled) {
                    Image(systemName: "clock")
                }
                .toggleStyle(.button)
                .help("Auto Refresh")
                .onChange(of: viewModel.autoRefreshEnabled) { _, _ in
                    DispatchQueue.main.async {
                        viewModel.startAutoRefresh()
                    }
                }
                .onChange(of: viewModel.refreshInterval) { _, _ in
                    DispatchQueue.main.async {
                        viewModel.startAutoRefresh()
                    }
                }
            }

            ToolbarItemGroup(placement: .primaryAction) {
                if let port = viewModel.ports.first(where: { $0.id == selectedPort }), let url = port.detectedURL {
                    Button("Open URL") {
                        NSWorkspace.shared.open(url)
                    }
                }

                if let port = viewModel.ports.first(where: { $0.id == selectedPort }) {
                    Button("Kill Port") {
                        Task { await PortKiller.kill(port: port) }
                    }
                }
            }
        }
        .onAppear {
            DispatchQueue.main.async {
                Task { await viewModel.refresh() }
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ports")
                    .font(.title2)
                    .bold()

                Button(action: { Task { await viewModel.refresh() } }) {
                    Text(lastSyncText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Click to refresh")
            }

            Spacer()

            TextField("Filter", text: $viewModel.filterText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 220)
        }
        .padding()
    }

    private var table: some View {
        Table(viewModel.filteredPorts(), selection: $selectedPort) {
            TableColumn("Port") { port in
                Text(String(port.port))
            }
            TableColumn("Process") { port in
                Text(port.processName)
            }
            TableColumn("User") { port in
                Text(port.user)
            }
            TableColumn("Protocol") { port in
                Text(port.protocolName)
            }
            TableColumn("Local Address") { port in
                Text(port.localAddress)
            }
            TableColumn("URL") { port in
                if let url = port.detectedURL {
                    Text(url.absoluteString)
                        .lineLimit(1)
                } else {
                    Text("—")
                        .foregroundStyle(.secondary)
                }
            }
            TableColumn("Status") { port in
                Text(port.urlStatus.rawValue)
                    .foregroundStyle(port.urlStatus == .unknown ? .secondary : .primary)
            }
        }
        .tableStyle(.inset)
    }

    private var lastSyncText: String {
        guard let lastSync = viewModel.lastSync else { return "Last sync: —" }
        let formatter = TimestampFormatter.shared
        return "Last sync: \(formatter.string(from: lastSync))"
    }
}
