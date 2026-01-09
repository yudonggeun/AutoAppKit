//
//  ProjectModels.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import Foundation
import SwiftData

@Model
class GradientStop {
    var id: String
    var colorHex: String
    var offset: Double // 0.0 to 1.0
    
    init(colorHex: String, offset: Double) {
        self.id = UUID().uuidString
        self.colorHex = colorHex
        self.offset = offset
    }
}

enum BackgroundStyleType: String, Codable, CaseIterable {
    case solid = "Solid"
    case linear = "Linear"
    case radial = "Radial"
    case angular = "Angular"
}

@Model
final class Project {
    @Attribute(.unique) var id: String
    var name: String
    var bundleId: String?
    var selectedLanguage: String
    var supportedLanguages: [String]
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade)
    var screenshotTools: [ScreenshotToolData] = []
    
    init(name: String, bundleId: String? = nil, selectedLanguage: String = "en", supportedLanguages: [String] = ["en"]) {
        self.id = UUID().uuidString
        self.name = name
        self.bundleId = bundleId
        self.selectedLanguage = selectedLanguage
        self.supportedLanguages = supportedLanguages
        self.createdAt = Date()
    }
}

@Model
final class ScreenshotToolData {
    @Attribute(.unique) var id: String
    var title: String
    
    @Relationship(deleteRule: .cascade)
    var frames: [FrameData] = []
    
    var project: Project?
    var zoomScale: Double = 1.0
    
    init(title: String) {
        self.id = UUID().uuidString
        self.title = title
        self.zoomScale = 1.0
    }
}

@Model
final class FrameData {
    @Attribute(.unique) var id: String
    var name: String
    var desc: String? // 'description' is a reserved property name in Swift
    var width: Double
    var height: Double
    var x: Double = 0
    var y: Double = 0
    var layoutType: String // LayoutType enum as String
    var spacing: Double = 0
    var scale: Double = 1.0
    var clipsToBounds: Bool = true
    
    // Storage for manual dimensions when Fit Content is enabled
    var storedWidth: Double = 0
    var storedHeight: Double = 0
    
    // Padding properties
    var paddingTop: Double = 0
    var paddingLeading: Double = 0
    var paddingTrailing: Double = 0
    var paddingBottom: Double = 0
    
    // Background style stored as properties for simplicity in SwiftData
    var bgColorHex: String?
    var bgStyleType: String = BackgroundStyleType.solid.rawValue
    @Relationship(deleteRule: .cascade) var gradientStops: [GradientStop] = []
    
    @Relationship(deleteRule: .cascade)
    var elements: [CanvasElement] = []
    
    @Relationship(deleteRule: .cascade)
    var subFrames: [FrameData] = []
    
    var parentFrame: FrameData?
    var toolData: ScreenshotToolData?
    
    init(name: String, width: Double, height: Double, layoutType: LayoutType = .freeFlow) {
        self.id = UUID().uuidString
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

@Model
final class CanvasElement {
    @Attribute(.unique) var id: String
    var desc: String?
    var type: String // ElementType as String
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    
    // Auto-sizing storage
    var storedWidth: Double = 0
    var storedHeight: Double = 0
    
    // Localized content: [LanguageCode: Content]
    var localizedContent: [String: String] = [:]
    
    // Image specific
    var imageAssetPath: String?
    var imageData: Data?
    var imageAspectRatio: Double?
    var isRatioLocked: Bool = true
    
    // Style properties
    var fontName: String?
    var fontSize: Double?
    var fontColorHex: String?
    var fontStyleType: String = BackgroundStyleType.solid.rawValue
    @Relationship(deleteRule: .cascade) var fontGradientStops: [GradientStop] = []
    
    var frameData: FrameData?
    
    init(type: ElementType, x: Double, y: Double, width: Double, height: Double) {
        self.id = UUID().uuidString
        self.type = type.rawValue
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.storedWidth = width
        self.storedHeight = height
        self.fontColorHex = "#000000"
        self.fontStyleType = BackgroundStyleType.solid.rawValue
        self.fontGradientStops = [
            GradientStop(colorHex: "#000000", offset: 0.0),
            GradientStop(colorHex: "#333333", offset: 1.0)
        ]
        self.isRatioLocked = true
    }
}

enum FrameSizePreset: String, CaseIterable, Codable {
    case iphone67 = "iPhone 6.7 inch (1290x2796)"
    case iphone65 = "iPhone 6.5 inch (1242x2688)"
    case iphone55 = "iPhone 5.5 inch (1242x2208)"
    case ipad129 = "iPad 12.9 inch (2048x2732)"
    case android = "Android (1080x1920)"
    case custom = "Custom"
    
    var size: (width: Double, height: Double) {
        switch self {
        case .iphone67: return (1290 / 3, 2796 / 3) // Scale down for UI
        case .iphone65: return (1242 / 3, 2688 / 3)
        case .iphone55: return (1242 / 3, 2208 / 3)
        case .ipad129: return (2048 / 4, 2732 / 4)
        case .android: return (1080 / 3, 1920 / 3)
        case .custom: return (0, 0)
        }
    }
}

enum LayoutType: String, Codable {
    case freeFlow
    case horizontal
    case vertical
    case horizontalGrid
    case verticalGrid
}

enum ElementType: String, Codable {
    case text
    case image
}
