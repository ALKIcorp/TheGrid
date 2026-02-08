import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationSplitView {
            List(selection: $appState.selectedSidebarItem) {
                ForEach(AppState.SidebarItem.allCases) { item in
                    Label(item.rawValue, systemImage: iconName(for: item))
                        .tag(item as AppState.SidebarItem?)
                }
            }
            .listStyle(.sidebar)
        } detail: {
            switch appState.selectedSidebarItem ?? .ports {
            case .ports:
                PortsView()
            case .database:
                DatabaseView()
            case .settings:
                SettingsView()
            }
        }
    }

    private func iconName(for item: AppState.SidebarItem) -> String {
        switch item {
        case .ports:
            return "dot.radiowaves.left.and.right"
        case .database:
            return "cylinder"
        case .settings:
            return "gearshape"
        }
    }
}
