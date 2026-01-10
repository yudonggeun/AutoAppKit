//
//  RecursiveLayerView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import UniformTypeIdentifiers

@available(macOS 14, *)
struct HierarchyItem: Codable, Transferable {
    let id: UUID
    let type: ItemType
    
    enum ItemType: String, Codable {
        case frame, element
    }
    
    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}

@available(macOS 14, *)
struct RecursiveLayerView: View {
    var frame: FrameData
    @Environment(ScreenshotToolState.self) private var toolState
    
    var body: some View {
        DisclosureGroup(isExpanded: .constant(true)) {
            ForEach(frame.allChildren) { member in
                switch member {
                case .frame(let subFrame):
                    RecursiveLayerView(frame: subFrame)
                case .element(let element):
                    Label {
                        Text(element.desc ?? (element.type == ElementType.text.rawValue ? "Text" : "Image"))
                            .font(.subheadline)
                    } icon: {
                        Image(systemName: element.type == ElementType.text.rawValue ? "textformat" : "photo")
                            .foregroundStyle(element.type == ElementType.text.rawValue ? .blue : .green)
                    }
                    .tag(element.internalId)
                    .draggable(HierarchyItem(id: element.internalId, type: .element))
                }
            }
            .onMove { indices, newOffset in
                moveItems(from: indices, to: newOffset)
            }
        } label: {
            Label(frame.name, systemImage: "square")
                .tag(frame.internalId)
                .draggable(HierarchyItem(id: frame.internalId, type: .frame))
        }
        .dropDestination(for: HierarchyItem.self) { items, location in
            guard let item = items.first else { return false }
            return handleDrop(item: item)
        }
    }
}

@available(macOS 14, *)
extension RecursiveLayerView {
    private func moveItems(from source: IndexSet, to destination: Int) {
        var children = frame.allChildren
        children.move(fromOffsets: source, toOffset: destination)
        
        // Update z-indices based on new order
        for (index, member) in children.enumerated() {
            switch member {
            case .frame(let sf): sf.zIndex = index
            case .element(let el): el.zIndex = index
            }
        }
    }
    
    private func handleDrop(item: HierarchyItem) -> Bool {
        // Can't drop onto self
        if item.id == frame.internalId { return false }
        
        toolState.move(childId: item.id, to: frame)
        return true
    }
}
