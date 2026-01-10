import Foundation
import SwiftData
import SwiftUI

@available(macOS 14, *)
@Model
final class TextCanvasElement: CanvasElementProtocol {
    @Attribute(.unique) var internalId: UUID
    var desc: String?
    var type: String = ElementType.text.rawValue
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int = 0
    
    var storedWidth: Double = 0
    var storedHeight: Double = 0
    
    var frameData: FrameData?
    
    var localizedContent: [String: String] = [:]
    
    var fontName: String?
    var fontSize: Double?
    var fontColorHex: String?
    var fontStyleType: String = BackgroundStyleType.solid.rawValue
    var textAlignment: String = "center"
    var lineSpacing: Double = 0
    @Relationship(deleteRule: .cascade) var fontGradientStops: [GradientStop] = []
    
    init(x: Double, y: Double, width: Double, height: Double) {
        self.internalId = UUID()
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.storedWidth = width
        self.storedHeight = height
        self.fontColorHex = "#000000"
        self.fontStyleType = BackgroundStyleType.solid.rawValue
        self.textAlignment = "center"
        self.fontSize = 16
        self.fontGradientStops = [
            GradientStop(colorHex: "#000000", offset: 0.0),
            GradientStop(colorHex: "#333333", offset: 1.0)
        ]
    }
    
}

@available(macOS 14, *)
extension TextCanvasElement {
    @MainActor
    func render(language: String, baseLanguage: String) -> AnyView {
        let text = localizedContent[language] ?? localizedContent[baseLanguage] ?? "Empty Text"
        let type = BackgroundStyleType(rawValue: fontStyleType) ?? .solid
        let rawStops = Array(fontGradientStops)
        let stops = rawStops.sorted(by: { $0.offset < $1.offset })
            .map { stop in
                Gradient.Stop(color: Color(hex: stop.colorHex), location: stop.offset)
            }
        
        let fontStyle: AnyShapeStyle
        switch type {
        case .solid:
            fontStyle = AnyShapeStyle(Color(hex: fontColorHex ?? "#000000"))
        case .linear:
            fontStyle = AnyShapeStyle(LinearGradient(stops: stops, startPoint: .topLeading, endPoint: .bottomTrailing))
        case .radial:
            fontStyle = AnyShapeStyle(RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: 200))
        case .angular:
            fontStyle = AnyShapeStyle(AngularGradient(stops: stops, center: .center))
        }

        return AnyView(
            Text(text)
                .font(.custom(fontName ?? "System", size: fontSize ?? 16))
                .foregroundStyle(fontStyle)
                .multilineTextAlignment(alignment(for: textAlignment))
                .lineSpacing(lineSpacing)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, alignment: frameAlignment(for: textAlignment))
        )
    }
    
    private func alignment(for textAlignment: String) -> TextAlignment {
        switch textAlignment {
        case "left": return .leading
        case "right": return .trailing
        default: return .center
        }
    }
    
    private func frameAlignment(for textAlignment: String) -> Alignment {
        switch textAlignment {
        case "left": return .leading
        case "right": return .trailing
        default: return .center
        }
    }
}
