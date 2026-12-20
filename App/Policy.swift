import Foundation

enum Policy {
    static func allowed(_ url: URL?) -> Bool {
        guard let url, url.scheme?.lowercased() == "https",
              url.user == nil, url.password == nil, url.port == nil || url.port == 443,
              let host = url.host?.lowercased() else { return false }
        return acceptedHost(host)
    }

    static func acceptedHost(_ host: String) -> Bool {
        host == "duolingo.com" || host.hasSuffix(".duolingo.com")
    }

    static func clamp(_ point: CGPoint, size: CGSize, side: CGFloat) -> CGPoint {
        CGPoint(x: max(0, min(point.x, size.width - side)),
                y: max(0, min(point.y, size.height - side)))
    }
}
