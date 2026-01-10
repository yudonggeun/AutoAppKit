import Foundation
import SwiftData

@available(macOS 14, *)
@Model
final class ScreenshotToolData {
    @Attribute(.unique) var internalId: UUID
    var id: UUID { internalId }
    var title: String
    
    @Relationship(deleteRule: .cascade)
    var frames: [FrameData] = []
    
    var project: Project?
    var zoomScale: Double = 1.0
    
    init(title: String) {
        self.internalId = UUID()
        self.title = title
        self.zoomScale = 1.0
    }
}
