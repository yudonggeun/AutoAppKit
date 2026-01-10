//
//  FrameInspector.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import SwiftData

struct FrameInspector: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var frame: FrameData
    @Environment(Project.self) private var project
    @State private var isUniformPadding = true
    @State private var showingDeleteConfirmation = false
    
    private var currentPreset: FrameSizePreset {
        FrameSizePreset.allCases.first { 
            abs($0.size.width - frame.width) < 0.1 && abs($0.size.height - frame.height) < 0.1
        } ?? .custom
    }
    
    var body: some View {
        Group {
            Section("Frame Properties") {
                TextField("Name", text: .init(get: { frame.name }, set: { frame.name = $0 }))
                TextField("Description", text: .init(get: { frame.desc ?? "" }, set: { frame.desc = $0 }))
                
                BackgroundStylePicker(
                    styleType: $frame.bgStyleType,
                    solidColorHex: $frame.bgColorHex,
                    stops: $frame.gradientStops
                )
                .padding(.vertical, 4)
                
                HStack {
                    Text("Clipping")
                    Spacer()
                    Toggle("Clips to Bounds", isOn: Binding<Bool>(get: { frame.clipsToBounds }, set: { frame.clipsToBounds = $0 }))
                        .labelsHidden()
                }
                
                HStack {
                    Text("Corner Radius")
                    Slider(value: $frame.cornerRadius, in: 0...100)
                    TextField("", value: $frame.cornerRadius, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 40)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Size Preset")
                        Spacer()
                        Picker("Preset", selection: Binding<FrameSizePreset>(
                            get: { currentPreset },
                            set: { preset in
                                if preset != .custom {
                                    frame.width = preset.size.width
                                    frame.height = preset.size.height
                                    frame.storedWidth = preset.size.width
                                    frame.storedHeight = preset.size.height
                                }
                            }
                        )) {
                            ForEach(FrameSizePreset.allCases, id: \.self) { preset in
                                Text(preset.rawValue).tag(preset)
                            }
                        }
                    }
                    
                    HStack {
                        Text("Dimensions")
                        Spacer()
                        Button(action: {
                            if frame.width == 0 && frame.height == 0 {
                                // Restore
                                frame.width = frame.storedWidth
                                frame.height = frame.storedHeight
                            } else {
                                // Fit Content (set to 0)
                                frame.storedWidth = frame.width
                                frame.storedHeight = frame.height
                                frame.width = 0
                                frame.height = 0
                            }
                        }) {
                            Text(frame.width == 0 && frame.height == 0 ? "Manual Size" : "Fit Content")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(4)
                        }
                    }
                    
                    if frame.width != 0 || frame.height != 0 {
                        HStack {
                            Text("Width")
                            Spacer()
                            TextField("W", value: Binding<Double>(get: { frame.width }, set: { 
                                frame.width = $0
                                frame.storedWidth = $0 // Sync stored if manually editing
                            }), format: .number)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 60)
                        }
                        HStack {
                            Text("Height")
                            Spacer()
                            TextField("H", value: Binding<Double>(get: { frame.height }, set: { 
                                frame.height = $0
                                frame.storedHeight = $0 // Sync stored if manually editing
                            }), format: .number)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 60)
                        }
                    } else {
                        Text("Auto-sizing enabled (Size: 0, 0)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
            
            Section("Layout") {
                Picker("Type", selection: .init(get: { LayoutType(rawValue: frame.layoutType) ?? .freeFlow }, set: { 
                    frame.layoutType = $0.rawValue 
                })) {
                    Text("Free Flow").tag(LayoutType.freeFlow)
                    Text("Horizontal").tag(LayoutType.horizontal)
                    Text("Vertical").tag(LayoutType.vertical)
                    Text("H-Grid").tag(LayoutType.horizontalGrid)
                    Text("V-Grid").tag(LayoutType.verticalGrid)
                }
                
                HStack {
                    Text("Spacing")
                    Slider(value: .init(get: { frame.spacing }, set: { 
                        frame.spacing = $0 
                    }), in: 0...100)
                }
            }
            
            
            Section("Padding") {
                Toggle("Uniform Padding", isOn: $isUniformPadding)
                
                if isUniformPadding {
                    HStack {
                        Text("All")
                        Slider(value: Binding<Double>(get: { frame.paddingTop }, set: { 
                            frame.paddingTop = $0
                            frame.paddingLeading = $0
                            frame.paddingTrailing = $0
                            frame.paddingBottom = $0
                        }), in: 0...100)
                    }
                } else {
                    VStack {
                        HStack {
                            Text("Top")
                            Slider(value: Binding<Double>(get: { frame.paddingTop }, set: { 
                                frame.paddingTop = $0
                            }), in: 0...100)
                        }
                        HStack {
                            Text("Leading")
                            Slider(value: Binding<Double>(get: { frame.paddingLeading }, set: { 
                                frame.paddingLeading = $0
                            }), in: 0...100)
                        }
                        HStack {
                            Text("Trailing")
                            Slider(value: Binding<Double>(get: { frame.paddingTrailing }, set: { 
                                frame.paddingTrailing = $0
                            }), in: 0...100)
                        }
                        HStack {
                            Text("Bottom")
                            Slider(value: Binding<Double>(get: { frame.paddingBottom }, set: { 
                                frame.paddingBottom = $0
                            }), in: 0...100)
                        }
                    }
                }
            }
            
            Section("Actions") {
                Button(action: { addTextElement(to: frame) }) {
                    Label("Add Text", systemImage: "textformat")
                }
                Button(action: { addImageElement(to: frame) }) {
                    Label("Add Image", systemImage: "photo")
                }
                Button(action: { addSubFrame(to: frame) }) {
                    Label("Add Sub-Frame", systemImage: "square.on.square")
                }
                
                Divider()
                
                Button(role: .destructive, action: { showingDeleteConfirmation = true }) {
                    Label("Delete Frame", systemImage: "trash")
                }
                .foregroundColor(.red)
            }
        }
        .confirmationDialog("Delete Frame?", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                deleteFrame()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this frame and all its contents? This action cannot be undone.")
        }
    }
    
    private func deleteFrame() {
        showingDeleteConfirmation = false
        
        // If it's a subframe, we need to remove it from parent
        if let parent = frame.parentFrame {
            parent.subFrames.removeAll { $0.internalId == frame.internalId }
        } else if let tool = frame.toolData {
            tool.frames.removeAll { $0.internalId == frame.internalId }
        }
        modelContext.delete(frame)
    }
    
    private func addTextElement(to frame: FrameData) {
        let element = TextCanvasElement(x: 20, y: 20, width: 200, height: 50)
        element.zIndex = frame.allElements.count
        element.desc = "Text Element \(frame.allElements.count + 1)"
        element.localizedContent[project.selectedLanguage] = "New Text"
        frame.textElements.append(element)
    }
    
    private func addImageElement(to frame: FrameData) {
        let element = ImageCanvasElement(x: 20, y: 20, width: 100, height: 100)
        element.zIndex = frame.allElements.count
        element.imageAssetPath = "photo"
        element.desc = "Image Element \(frame.allElements.count + 1)"
        frame.imageElements.append(element)
    }
    
    private func addSubFrame(to frame: FrameData) {
        let subFrame = FrameData(name: "Sub-Frame \(frame.subFrames.count + 1)", width: 150, height: 150)
        subFrame.x = 20
        subFrame.y = 20
        frame.subFrames.append(subFrame)
    }
}
