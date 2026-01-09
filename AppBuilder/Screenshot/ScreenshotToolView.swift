//
//  ScreenshotToolView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ScreenshotToolView: View {
    @Bindable var tool: ScreenshotToolData
    var project: Project
    @Environment(\.modelContext) private var modelContext
    
    @State private var selectedFrameId: String?
    @State private var selectedElementId: String?
    
    @State private var isWaitingForAI = false
    @State private var showAIResult = false
    @State private var aiMessage = ""
    
    var body: some View {
        HStack(spacing: 0) {
            // Left Sidebar (Layers)
            VStack(alignment: .leading) {
                HStack {
                    Text("Layers")
                        .font(.headline)
                    Spacer()
                    Button(action: addFrame) {
                        Image(systemName: "plus.square")
                    }
                    .buttonStyle(.plain)
                    .help("Add New Frame")
                }
                .padding()
                
                List(selection: $selectedFrameId) {
                    ForEach(tool.frames) { frame in
                        RecursiveLayerView(frame: frame, selection: $selectedFrameId)
                    }
                }
            }
            .frame(width: 200)
            .background(Color(.windowBackgroundColor))
            
            Divider()
            
            // Canvas Area
            VStack(spacing: 0) {
                // Canvas Toolbar
                HStack {
                    Button(action: exportPNG) {
                        Label("Export PNG", systemImage: "photo")
                    }
                    Button(action: exportJSON) {
                        Label("Export JSON", systemImage: "doc.text")
                    }
                    
                    Divider().frame(height: 20).padding(.horizontal, 4)
                    
                    Button(action: getAIRecommendation) {
                        Label(isWaitingForAI ? "Analyzing..." : "AI Suggest", systemImage: "sparkles")
                    }
                    .disabled(isWaitingForAI)
                    .foregroundColor(.purple)
                    
                    Divider().frame(height: 20).padding(.horizontal, 4)
                    
                    HStack {
                        Image(systemName: "minus.magnifyingglass")
                        Slider(value: $tool.zoomScale, in: 0.1...3.0)
                            .frame(width: 100)
                        Image(systemName: "plus.magnifyingglass")
                        Text(String(format: "%.1f", tool.zoomScale))
                            .font(.caption.monospacedDigit())
                    }
                    
                    Spacer()
                    LanguageSwitcher(project: project)
                }
                .padding(8)
                .background(Color(.windowBackgroundColor))
                
                Divider()
                
                ScrollView([.vertical, .horizontal]) {
                    VStack(alignment: .leading, spacing: 40) {
                        ForEach(project.supportedLanguages, id: \.self) { lang in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(lang.uppercased())
                                    .font(.title3.bold())
                                    .padding(.horizontal)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                                
                                HStack(spacing: 30) {
                                    ForEach(tool.frames) { frame in
                                        FrameView(frame: frame, language: lang, zoomScale: $tool.zoomScale, selectedFrameId: $selectedFrameId, selectedElementId: $selectedElementId)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            Divider().padding(.vertical)
                        }
                    }
                    .padding()
                }
            }
            .background(Color(.controlBackgroundColor))
            
            Divider()
            
            // Right Sidebar (Inspector)
            VStack {
                Text("Inspector")
                    .font(.headline)
                    .padding()
                
                if let selection = findSelection() {
                    InspectorView(selection: selection, project: project, selectedFrameId: $selectedFrameId, selectedElementId: $selectedElementId)
                } else {
                    ContentUnavailableView("No Selection", systemImage: "cursorarrow.click.2", description: Text("Select a frame or element to edit its properties"))
                }
                Spacer()
            }
            .frame(width: 250)
            .background(Color(.windowBackgroundColor))
        }
        .alert("AI Recommendation", isPresented: $showAIResult) {
            Button("Apply Suggestions") {
                AIManager.applyAIRecommendation(to: project, tool: tool)
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(aiMessage)
        }
    }
    
    private func addFrame() {
        let preset = FrameSizePreset.iphone67
        let newFrame = FrameData(name: "Frame \(tool.frames.count + 1)", width: preset.size.width, height: preset.size.height)
        newFrame.x = 0 // Relative position in grid cell
        newFrame.y = 0
        tool.frames.append(newFrame)
        selectedFrameId = newFrame.id
    }
    
    private func findSelection() -> SelectionType? {
        if let frameId = selectedFrameId {
            // Check if it's a frame
            if let frame = findFrame(in: tool.frames, id: frameId) {
                return .frame(frame)
            }
            // Check if it's an element (selected from layer list)
            if let element = findElement(in: tool.frames, id: frameId) {
                return .element(element)
            }
        }
        if let elementId = selectedElementId {
            if let element = findElement(in: tool.frames, id: elementId) {
                return .element(element)
            }
        }
        return nil
    }
    
    private func findFrame(in frames: [FrameData], id: String) -> FrameData? {
        for frame in frames {
            if frame.id == id { return frame }
            if let child = findFrame(in: frame.subFrames, id: id) { return child }
        }
        return nil
    }
    
    private func findElement(in frames: [FrameData], id: String) -> CanvasElement? {
        for frame in frames {
            if let element = frame.elements.first(where: { $0.id == id }) { return element }
            if let child = findElement(in: frame.subFrames, id: id) { return child }
        }
        return nil
    }
    
    private func exportPNG() {
        guard let frameId = selectedFrameId,
              let frame = findFrame(in: tool.frames, id: frameId) else { return }
        
        // Hide selection for export
        let canvasView = FrameView(frame: frame, language: project.selectedLanguage, zoomScale: .constant(1.0), selectedFrameId: .constant(nil), selectedElementId: .constant(nil))
            .environment(\.modelContext, modelContext)
        
        ExportManager.exportToPNG(view: canvasView, frame: .init(x: 0, y: 0, width: frame.width, height: frame.height)) { data in
            guard let data = data else { return }
            saveToFile(data: data, filename: "\(frame.name).png", allowedTypes: ["png"])
        }
    }
    
    private func getAIRecommendation() {
        isWaitingForAI = true
        AIManager.requestRecommendation(for: project, tool: tool) { message in
            self.aiMessage = message
            self.isWaitingForAI = false
            self.showAIResult = true
        }
    }
    
    private func exportJSON() {
        let jsonString = ExportManager.exportToJSON(project: project, tool: tool)
        if let data = jsonString.data(using: .utf8) {
            saveToFile(data: data, filename: "project_export.json", allowedTypes: ["json"])
        }
    }
    
    private func saveToFile(data: Data, filename: String, allowedTypes: [String]) {
        DispatchQueue.main.async {
            let savePanel = NSSavePanel()
            savePanel.allowedContentTypes = allowedTypes.compactMap { self.utType(for: $0) }
            savePanel.canCreateDirectories = true
            savePanel.isExtensionHidden = false
            savePanel.title = "Export \(filename)"
            savePanel.nameFieldStringValue = filename
            
            savePanel.begin { result in
                if result == .OK, let url = savePanel.url {
                    try? data.write(to: url)
                }
            }
        }
    }
    
    private func utType(for extension: String) -> UTType? {
        if `extension` == "png" { return .png }
        if `extension` == "json" { return .json }
        return nil
    }
}


enum SelectionType {
    case frame(FrameData)
    case element(CanvasElement)
}
