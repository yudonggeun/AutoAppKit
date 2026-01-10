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
    var zIndex: Int = 0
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
    
    @Transient
    var allChildren: [FrameMember] {
        let frames = subFrames.map { FrameMember.frame($0) }
        let elements = (textElements as [any CanvasElementProtocol] + imageElements as [any CanvasElementProtocol]).map { FrameMember.element($0) }
        return (frames + elements).sorted { $0.zIndex < $1.zIndex }
    }
    
    func normalizeZIndices() {
        let sorted = allChildren
        for (index, member) in sorted.enumerated() {
            switch member {
            case .frame(let sf): sf.zIndex = index
            case .element(let el): el.zIndex = index
            }
        }
    }
    
    func bringToFront(_ childId: UUID) {
        let sorted = allChildren
        guard let member = sorted.first(where: { $0.id == childId }) else { return }
        
        let maxZ = sorted.map { $0.zIndex }.max() ?? 0
        
        switch member {
        case .frame(let sf): sf.zIndex = maxZ + 1
        case .element(let el): el.zIndex = maxZ + 1
        }
        normalizeZIndices()
    }
    
    func sendToBack(_ childId: UUID) {
        let sorted = allChildren
        guard let member = sorted.first(where: { $0.id == childId }) else { return }
        
        let minZ = sorted.map { $0.zIndex }.min() ?? 0
        
        switch member {
        case .frame(let sf): sf.zIndex = minZ - 1
        case .element(let el): el.zIndex = minZ - 1
        }
        normalizeZIndices()
    }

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
