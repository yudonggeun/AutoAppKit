//
//  RecursiveLayerView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI

@available(macOS 14, *)
struct RecursiveLayerView: View {
    var frame: FrameData
    @Environment(ScreenshotToolState.self) private var toolState
    
    var body: some View {
        DisclosureGroup(isExpanded: .constant(true)) {
            ForEach(frame.subFrames) { subFrame in
                RecursiveLayerView(frame: subFrame)
            }
            ForEach(frame.allElements, id: \.internalId) { element in
                Label {
                    Text(element.desc ?? (element.type == ElementType.text.rawValue ? "Text" : "Image"))
                        .font(.subheadline)
                } icon: {
                    Image(systemName: element.type == ElementType.text.rawValue ? "textformat" : "photo")
                        .foregroundStyle(element.type == ElementType.text.rawValue ? .blue : .green)
                }
                .tag(element.internalId)
            }
        } label: {
            Label(frame.name, systemImage: "square")
                .tag(frame.internalId)
        }
    }
}
