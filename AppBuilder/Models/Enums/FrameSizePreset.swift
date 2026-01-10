import Foundation

enum FrameSizePreset: String, CaseIterable, Codable {
    case iphone67 = "iPhone 6.7 inch (1290x2796)"
    case iphone65 = "iPhone 6.5 inch (1242x2688)"
    case iphone55 = "iPhone 5.5 inch (1242x2208)"
    case ipad129 = "iPad 12.9 inch (2048x2732)"
    case android = "Android (1080x1920)"
    case custom = "Custom"
    
    var size: (width: Double, height: Double) {
        switch self {
        case .iphone67: return (1290, 2796)
        case .iphone65: return (1242, 2688)
        case .iphone55: return (1242, 2208)
        case .ipad129: return (2048, 2732)
        case .android: return (1080, 1920)
        case .custom: return (0, 0)
        }
    }
}
