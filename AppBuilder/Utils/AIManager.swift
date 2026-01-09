//
//  AIManager.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import Foundation
import SwiftUI

struct AIManager {
    static func requestRecommendation(for project: Project, tool: ScreenshotToolData, completion: @escaping (String) -> Void) {
        let currentJSON = ExportManager.exportToJSON(project: project, tool: tool)
        
        // Simulating external AI API call delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            let recommendation = """
            AI Recommendation:
            - Found \(tool.frames.count) frames.
            - Suggestions: 
                1. Add more vertical spacing in frame '\(tool.frames.first?.name ?? "Main")'.
                2. Use a bolder font for elements with ID 'Title'.
                3. We recommend adding a new frame for 'iPhone 14 Plus' for better coverage.
            """
            completion(recommendation)
        }
    }
    
    static func applyAIRecommendation(to project: Project, tool: ScreenshotToolData) {
        // In a real implementation, this would parse a returned JSON structure and update the model.
        // For the mock, we will just add a new recommended frame.
        
        let recommendedFrame = FrameData(name: "AI Recommended Frame", width: 428, height: 926) // iPhone 14 Plus
        recommendedFrame.x = 3000
        recommendedFrame.y = 2500
        recommendedFrame.bgColorHex = "#F0F0F0"
        recommendedFrame.desc = "Auto-generated recommendation for larger device"
        
        let titleElement = CanvasElement(type: .text, x: 214, y: 100, width: 300, height: 60)
        titleElement.id = "Recommended-Title"
        titleElement.desc = "AI suggested main title"
        titleElement.localizedContent[project.selectedLanguage] = "Smart Recommendation"
        titleElement.fontSize = 24
        titleElement.fontName = "System-Bold"
        
        recommendedFrame.elements.append(titleElement)
        tool.frames.append(recommendedFrame)
    }
}
