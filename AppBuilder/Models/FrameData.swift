import Foundation
import SwiftData

@available(macOS 14, *)
@Model
final class FrameData {
    @Attribute(.unique) var internalId: UUID
    var id: UUID { internalId }
    var name: String
    var desc: String?
    var width: Double
    var height: Double
    var x: Double = 0
    var y: Double = 0
    var layoutType: String
    var spacing: Double = 0
    var scale: Double = 1.0
    var clipsToBounds: Bool = true
    
    var storedWidth: Double = 0
    var storedHeight: Double = 0
    var cornerRadius: Double = 0
    
    var paddingTop: Double = 0
    var paddingLeading: Double = 0
    var paddingTrailing: Double = 0
    var paddingBottom: Double = 0
    
    var bgColorHex: String?
    var bgStyleType: String = BackgroundStyleType.solid.rawValue
    @Relationship(deleteRule: .cascade) var gradientStops: [GradientStop] = []
    
    @Relationship(deleteRule: .cascade)
    var textElements: [TextCanvasElement] = []
    
    @Relationship(deleteRule: .cascade)
    var imageElements: [ImageCanvasElement] = []
    
    @Transient
    var allElements: [any CanvasElementProtocol] {
        let combined: [any CanvasElementProtocol] = (textElements as [any CanvasElementProtocol]) + (imageElements as [any CanvasElementProtocol])
        return combined.sorted(by: { $0.zIndex < $1.zIndex })
    }
    
    @Relationship(deleteRule: .cascade)
    var subFrames: [FrameData] = []
    
    var parentFrame: FrameData?
    var toolData: ScreenshotToolData?
    
    init(name: String, width: Double, height: Double, layoutType: LayoutType = .freeFlow) {
        self.internalId = UUID()
        self.name = name
        self.width = width
        self.height = height
        self.storedWidth = width
        self.storedHeight = height
        self.layoutType = layoutType.rawValue
        self.spacing = 0
        self.bgColorHex = "#FFFFFF"
        self.bgStyleType = BackgroundStyleType.solid.rawValue
        self.gradientStops = [
            GradientStop(colorHex: "#FFFFFF", offset: 0.0),
            GradientStop(colorHex: "#000000", offset: 1.0)
        ]
    }
}
