//
//  ExportManager.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import Foundation
import SwiftUI
import AppKit

struct ExportManager {
    static func exportToPNG(view: some View, frame: CGRect, completion: @escaping (Data?) -> Void) {
        var renderer = ImageRenderer(content: view)
        renderer.scale = 3.0 // High resolution (@3x)
        renderer.proposedSize = .init(width: frame.width, height: frame.height)
        
        if let nsImage = renderer.nsImage {
            if let tiffData = nsImage.tiffRepresentation,
               let bitmapImage = NSBitmapImageRep(data: tiffData) {
                let pngData = bitmapImage.representation(using: .png, properties: [:])
                completion(pngData)
            } else {
                completion(nil)
            }
        } else {
            completion(nil)
        }
    }
    
    static func exportToJSON(project: Project, tool: ScreenshotToolData) -> String {
        let exportData = ProjectExport(
            projectInfo: .init(name: project.name, languages: project.supportedLanguages),
            canvas: tool.frames.map { encodeFrame($0, project: project) }
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        if let data = try? encoder.encode(exportData),
           let jsonString = String(data: data, encoding: .utf8) {
            return jsonString
        }
        return "{}"
    }
    
    private static func encodeFrame(_ frame: FrameData, project: Project) -> FrameExport {
        let children: [ExportItem] = frame.subFrames.map { .frame(encodeFrame($0, project: project)) } +
                                     frame.allElements.map { .element(encodeElement($0, project: project)) }
        
        return FrameExport(
            id: frame.internalId.uuidString,
            type: "frame",
            description: frame.desc,
            name: frame.name,
            frame: .init(x: frame.x, y: frame.y, width: frame.width, height: frame.height),
            layoutType: frame.layoutType,
            children: children
        )
    }
    
    private static func encodeElement(_ element: any CanvasElementProtocol, project: Project) -> ElementExport {
        var content: [String: String] = [:]
        var font: String? = nil
        var size: Double? = nil
        var color: String? = nil
        
        if let text = element as? TextCanvasElement {
            content = text.localizedContent
            font = text.fontName
            size = text.fontSize
            color = text.fontColorHex
        } else if let img = element as? ImageCanvasElement {
            content = img.localizedImageAssetPaths
        }
        
        return ElementExport(
            id: element.internalId.uuidString,
            type: element.type,
            description: element.desc,
            frame: .init(x: element.x, y: element.y, width: element.width, height: element.height),
            content: content,
            style: .init(font: font, size: size, color: color)
        )
    }
}

// Codable structures for Export
struct ProjectExport: Codable {
    let projectInfo: ProjectInfoExport
    let canvas: [FrameExport]
    
    enum CodingKeys: String, CodingKey {
        case projectInfo = "project_info"
        case canvas
    }
}

struct ProjectInfoExport: Codable {
    let name: String
    let languages: [String]
}

struct FrameExport: Codable {
    let id: String
    let type: String
    let description: String?
    let name: String
    let frame: RectExport
    let layoutType: String
    let children: [ExportItem]
    
    enum CodingKeys: String, CodingKey {
        case id, type, description, name, frame, children
        case layoutType = "layout_type"
    }
}

enum ExportItem: Codable {
    case frame(FrameExport)
    case element(ElementExport)
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .frame(let frame): try container.encode(frame)
        case .element(let element): try container.encode(element)
        }
    }
}

// Simplified version for the exercise
struct ElementExport: Codable {
    let id: String
    let type: String
    let description: String?
    let frame: RectExport
    let content: [String: String]
    let style: StyleExport
}

struct RectExport: Codable {
    let x, y, width, height: Double
}

struct StyleExport: Codable {
    let font: String?
    let size: Double?
    let color: String?
}
