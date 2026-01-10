import Foundation
import SwiftData
import SwiftUI

@available(macOS 14, *)
@Model
final class ImageCanvasElement: CanvasElementProtocol {
    @Attribute(.unique) var internalId: UUID
    var desc: String?
    var type: String = ElementType.image.rawValue
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int = 0
    
    var storedWidth: Double = 0
    var storedHeight: Double = 0
    
    var frameData: FrameData?
    
    var imageAssetPath: String?
    var imageData: Data?
    var localizedImageAssetPaths: [String: String] = [:]
    var localizedImageData: [String: Data] = [:]
    var localizedImageAspectRatios: [String: Double] = [:]
    var imageAspectRatio: Double? // For backwards compatibility or global fallbacks
    var isRatioLocked: Bool = true
    var cornerRadius: Double = 0
    
    init(x: Double, y: Double, width: Double, height: Double) {
        self.internalId = UUID()
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.storedWidth = width
        self.storedHeight = height
        self.isRatioLocked = true
    }
    
}

@available(macOS 14, *)
extension ImageCanvasElement {
    @MainActor
    func render(language: String, baseLanguage: String) -> AnyView {
        let currentImageData = localizedImageData[language] ?? localizedImageData[baseLanguage] ?? imageData
        
        if let data = currentImageData, let nsImage = NSImage(data: data) {
            return AnyView(
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            )
        } else {
            let assetPath = localizedImageAssetPaths[language] ?? localizedImageAssetPaths[baseLanguage] ?? imageAssetPath ?? "photo"
            return AnyView(
                Image(systemName: assetPath)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            )
        }
    }
    
    func currentAspectRatio(language: String, baseLanguage: String) -> Double? {
        localizedImageAspectRatios[language] ?? localizedImageAspectRatios[baseLanguage] ?? imageAspectRatio
    }
}
