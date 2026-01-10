//
//  CanvasElementView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI

@available(macOS 14, *)
struct CanvasElementView: View {
    var element: any CanvasElementProtocol
    var language: String
    
    @Environment(Project.self) private var project
    @Environment(ScreenshotToolState.self) private var toolState
    
    var canDrag: Bool = true
    var isExporting: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !isExporting {
                Text(element.desc ?? (element.type == ElementType.text.rawValue ? "Text" : "Image"))
                    .font(.system(size: 8, weight: .bold))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(toolState.isSelected(elementId: element.internalId, language: language) ? Color.blue : Color.gray.opacity(0.5))
                    .cornerRadius(2)
                    .foregroundColor(.white)
                    .offset(y: -4)
            }
            
            Group {
                element.render(language: language, baseLanguage: project.baseLanguage)
            }
            .frame(width: element.width == 0 ? nil : element.width, 
                   height: element.height == 0 ? nil : element.height)
            .border((!isExporting && toolState.isSelected(elementId: element.internalId, language: language)) ? Color.blue : Color.clear, width: 2)
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            toolState.selectElement(element, language: language, isGlobal: true)
        }
        .onTapGesture(count: 1) {
            toolState.selectElement(element, language: language, isGlobal: false)
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    if canDrag {
                        var mutableElement = element
                        mutableElement.x += value.translation.width
                        mutableElement.y += value.translation.height
                    }
                }
        )
    }
}
