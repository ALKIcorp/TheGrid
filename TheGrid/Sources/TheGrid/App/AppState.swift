import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {
    enum SidebarItem: String, CaseIterable, Identifiable {
        case ports = "Ports"
        case database = "Database"
        case settings = "Settings"

        var id: String { rawValue }
    }

    @Published var selectedSidebarItem: SidebarItem? = .ports
}
