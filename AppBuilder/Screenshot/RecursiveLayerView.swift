//
//  RecursiveLayerView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI

struct RecursiveLayerView: View {
    var frame: FrameData
    @Binding var selection: String?
    
    var body: some View {
        DisclosureGroup(isExpanded: .constant(true)) {
            ForEach(frame.subFrames) { subFrame in
                RecursiveLayerView(frame: subFrame, selection: $selection)
            }
            ForEach(frame.elements) { element in
                Label {
                    Text(element.desc ?? (element.type == ElementType.text.rawValue ? "Text" : "Image"))
                        .font(.subheadline)
                } icon: {
                    Image(systemName: element.type == ElementType.text.rawValue ? "textformat" : "photo")
                        .foregroundStyle(element.type == ElementType.text.rawValue ? .blue : .green)
                }
                .tag(element.id)
            }
        } label: {
            Label(frame.name, systemImage: "square")
                .tag(frame.id)
        }
    }
}
