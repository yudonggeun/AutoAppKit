//
//  FrameView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI

@available(macOS 14, *)
struct FrameView: View {
    @Bindable var frame: FrameData
    var language: String
    
    @Environment(Project.self) private var project
    @Environment(ScreenshotToolData.self) private var tool
    @Environment(ScreenshotToolState.self) private var toolState
    
    var isTopLevel: Bool = true
    var zoomScaleOverride: Double? = nil
    
    private var effectiveZoomScale: Double {
        zoomScaleOverride ?? toolState.zoomScale
    }
    
    @State private var gestureScale: CGFloat = 1.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(frame.name)
                .font(.caption)
                .padding(.horizontal, 6)
                .background(toolState.isSelected(frameId: frame.internalId, language: language) ? Color.blue : Color.gray.opacity(0.5))
                .cornerRadius(4)
                .foregroundColor(.white)
                .scaleEffect(1.0)
            
            ZStack(alignment: .topLeading) {
                // Background
                RoundedRectangle(cornerRadius: frame.cornerRadius)
                    .fill(backgroundStyle)
                    .frame(width: frame.width == 0 ? nil : frame.width, 
                           height: frame.height == 0 ? nil : frame.height)
                    .overlay(
                        RoundedRectangle(cornerRadius: frame.cornerRadius)
                            .strokeBorder(toolState.isSelected(frameId: frame.internalId, language: language) ? Color.blue : Color.gray.opacity(0.2), lineWidth: toolState.selectedFrames.contains(frame.internalId) ? 2 : 1)
                    )
                
                // Content with Native SwiftUI Layouts
                Group {
                    let layout = LayoutType(rawValue: frame.layoutType) ?? .freeFlow
                    let spacing = frame.spacing
                    
                    switch layout {
                    case .freeFlow:
                        ZStack(alignment: .topLeading) {
                            contentLayers
                        }
                    case .vertical:
                        VStack(spacing: spacing) {
                            contentLayers
                        }
                    case .horizontal:
                        HStack(spacing: spacing) {
                            contentLayers
                        }
                    case .verticalGrid:
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: spacing) {
                            contentLayers
                        }
                    case .horizontalGrid:
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: spacing) {
                            contentLayers
                        }
                    }
                }
                .padding(EdgeInsets(top: frame.paddingTop, leading: frame.paddingLeading, bottom: frame.paddingBottom, trailing: frame.paddingTrailing))
                .frame(width: frame.width == 0 ? nil : frame.width, 
                       height: frame.height == 0 ? nil : frame.height)
            }
            .if(isTopLevel) { 
                $0.scaleEffect(effectiveZoomScale * gestureScale, anchor: .topLeading)
                  .frame(width: frame.width == 0 ? nil : frame.width * (effectiveZoomScale * gestureScale),
                         height: frame.height == 0 ? nil : frame.height * (effectiveZoomScale * gestureScale),
                         alignment: .topLeading)
            }
            .if(frame.clipsToBounds) { $0.clipShape(RoundedRectangle(cornerRadius: frame.cornerRadius)) }
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                toolState.selectFrame(frame.internalId, language: language, isGlobal: true)
            }
            .onTapGesture(count: 1) {
                toolState.selectFrame(frame.internalId, language: language, isGlobal: false)
            }
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        gestureScale = value
                    }
                    .onEnded { value in
                        toolState.zoomScale *= value
                        gestureScale = 1.0
                    }
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        frame.x += value.translation.width
                        frame.y += value.translation.height
                    }
            )
        }
    }
    
    @ViewBuilder
    private var contentLayers: some View {
        ForEach(frame.subFrames) { subFrame in
            FrameView(frame: subFrame, language: language, isTopLevel: false)
                .offset(x: frame.layoutType == LayoutType.freeFlow.rawValue ? subFrame.x : 0,
                        y: frame.layoutType == LayoutType.freeFlow.rawValue ? subFrame.y : 0)
        }
        ForEach(frame.allElements, id: \.internalId) { element in
            CanvasElementView(element: element, language: language, canDrag: frame.layoutType == LayoutType.freeFlow.rawValue)
                .offset(x: frame.layoutType == LayoutType.freeFlow.rawValue ? element.x : 0,
                        y: frame.layoutType == LayoutType.freeFlow.rawValue ? element.y : 0)
        }
    }
    
    private var backgroundStyle: AnyShapeStyle {
        let type = BackgroundStyleType(rawValue: frame.bgStyleType) ?? .solid
        let rawStops = Array(frame.gradientStops)
        let stops = rawStops.sorted(by: { $0.offset < $1.offset })
            .map { stop in
                Gradient.Stop(color: Color(hex: stop.colorHex), location: stop.offset)
            }
        
        switch type {
        case .solid:
            return AnyShapeStyle(Color(hex: frame.bgColorHex ?? "#FFFFFF"))
        case .linear:
            return AnyShapeStyle(LinearGradient(stops: stops, startPoint: .topLeading, endPoint: .bottomTrailing))
        case .radial:
            return AnyShapeStyle(RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: 200))
        case .angular:
            return AnyShapeStyle(AngularGradient(stops: stops, center: .center))
        }
    }
}
