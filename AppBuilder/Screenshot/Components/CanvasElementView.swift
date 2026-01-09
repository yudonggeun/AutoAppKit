//
//  CanvasElementView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI

struct CanvasElementView: View {
    @Bindable var element: CanvasElement
    var language: String
    @Binding var selectedElementId: String?
    var canDrag: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(element.desc ?? (element.type == ElementType.text.rawValue ? "Text" : "Image"))
                .font(.system(size: 8, weight: .bold))
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(selectedElementId == element.id ? Color.blue : Color.gray.opacity(0.5))
                .cornerRadius(2)
                .foregroundColor(.white)
                .offset(y: -4)
            
            Group {
                if element.type == ElementType.text.rawValue {
                    Text(element.localizedContent[language] ?? "Empty Text")
                        .font(.custom(element.fontName ?? "System", size: element.fontSize ?? 16))
                        .foregroundStyle(fontStyle)
                } else {
                    if let imageData = element.imageData, let nsImage = NSImage(data: imageData) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else {
                        Image(systemName: element.imageAssetPath ?? "photo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundStyle(Color.gray)
                    }
                }
            }
            .frame(width: element.width == 0 ? nil : element.width, 
                   height: element.height == 0 ? nil : element.height)
            .border(selectedElementId == element.id ? Color.blue : Color.clear, width: 2)
            .onTapGesture {
                selectedElementId = element.id
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if canDrag {
                            element.x += value.translation.width
                            element.y += value.translation.height
                        }
                    }
            )
        }
    }
    
    private var fontStyle: AnyShapeStyle {
        let type = BackgroundStyleType(rawValue: element.fontStyleType) ?? .solid
        let rawStops = Array(element.fontGradientStops)
        let stops = rawStops.sorted(by: { $0.offset < $1.offset })
            .map { stop in
                Gradient.Stop(color: Color(hex: stop.colorHex), location: stop.offset)
            }
        
        switch type {
        case .solid:
            return AnyShapeStyle(Color(hex: element.fontColorHex ?? "#000000"))
        case .linear:
            return AnyShapeStyle(LinearGradient(stops: stops, startPoint: .topLeading, endPoint: .bottomTrailing))
        case .radial:
            return AnyShapeStyle(RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: 200))
        case .angular:
            return AnyShapeStyle(AngularGradient(stops: stops, center: .center))
        }
    }
}
