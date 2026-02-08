import Foundation

struct PortInfo: Identifiable, Hashable {
    enum URLStatus: String {
        case http = "HTTP"
        case https = "HTTPS"
        case unknown = "Unknown"
    }

    let id: String
    let pid: Int
    let processName: String
    let user: String
    let protocolName: String
    let localAddress: String
    let port: Int
    var detectedURL: URL?
    var urlStatus: URLStatus = .unknown

    init(pid: Int,
         processName: String,
         user: String,
         protocolName: String,
         localAddress: String,
         port: Int,
         detectedURL: URL? = nil,
         urlStatus: URLStatus = .unknown) {
        self.pid = pid
        self.processName = processName
        self.user = user
        self.protocolName = protocolName
        self.localAddress = localAddress
        self.port = port
        self.detectedURL = detectedURL
        self.urlStatus = urlStatus
        self.id = "\(pid)-\(protocolName)-\(port)-\(localAddress)"
    }
}
