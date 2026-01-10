//
//  ScreenshotToolView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

@available(macOS 14, *)
struct ScreenshotToolView: View {
    @Bindable var tool: ScreenshotToolData
    var project: Project
    @Environment(\.modelContext) private var modelContext
    
    @State private var toolState = ScreenshotToolState()
    
    @State private var isWaitingForAI = false
    @State private var showAIResult = false
    @State private var aiMessage = ""
    
    @State private var selectedExportLanguages: Set<String> = []
    @State private var showExportOptions = false
    @State private var canvasGestureScale: CGFloat = 1.0
    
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
                
                List(selection: Binding(
                    get: { toolState.selectedFrames.first ?? toolState.selectedTargets.first?.id },
                    set: { id in
                        if let id = id {
                            if findFrame(in: tool.frames, id: id) != nil {
                                toolState.selectFrame(id, language: project.selectedLanguage, isGlobal: false)
                            } else if let element = findElement(in: tool.frames, id: id) {
                                toolState.selectElement(element, language: project.selectedLanguage, isGlobal: false)
                            }
                        }
                    }
                )) {
                    ForEach(tool.frames) { frame in
                        RecursiveLayerView(frame: frame)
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
                    Menu {
                        Section("Included Languages") {
                            ForEach(project.supportedLanguages, id: \.self) { lang in
                                Toggle(isOn: Binding(
                                    get: { selectedExportLanguages.contains(lang) },
                                    set: { if $0 { selectedExportLanguages.insert(lang) } else { selectedExportLanguages.remove(lang) } }
                                )) {
                                    Text(lang.uppercased())
                                }
                            }
                        }
                        
                        Divider()
                        
                        Button(action: batchExportPNG) {
                            Label("Run Batch Export", systemImage: "arrow.down.doc.fill")
                        }
                        .disabled(selectedExportLanguages.isEmpty)
                        
                        Button(action: exportSinglePNG) {
                            Label("Export Current Selection", systemImage: "photo")
                        }
                        .disabled(!toolState.isFrameSelected)
                    } label: {
                        Label("Export PNG", systemImage: "photo")
                    }
                    .menuStyle(.button)
                    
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
                        Slider(value: $toolState.zoomScale, in: 0.1...3.0)
                            .frame(width: 100)
                        Image(systemName: "plus.magnifyingglass")
                        Text(String(format: "%.1f", toolState.zoomScale))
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
                                        FrameView(frame: frame, language: lang)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            Divider().padding(.vertical)
                        }
                    }
                    .scaleEffect(canvasGestureScale)
                    .padding()
                }
                .highPriorityGesture(
                    MagnificationGesture()
                        .onChanged { value in
                            canvasGestureScale = value
                        }
                        .onEnded { value in
                            let newScale = toolState.zoomScale * value
                            toolState.zoomScale = min(max(newScale, 0.1), 3.0)
                            canvasGestureScale = 1.0
                        }
                )
            }
            .background(Color(.controlBackgroundColor))
            
            Divider()
            
            // Right Sidebar (Inspector)
            VStack {
                Text("Inspector")
                    .font(.headline)
                    .padding()
                
                if toolState.isFrameSelected {
                    if let frameId = toolState.selectedFrames.first, let frame = findFrame(in: tool.frames, id: frameId) {
                        FrameInspector(frame: frame)
                    }
                } else if toolState.isElementSelected {
                    ElementInspector()
                } else {
                    ContentUnavailableView("No Selection", systemImage: "cursorarrow.click.2", description: Text("Select a frame or element to edit its properties"))
                }
                Spacer()
            }
            .frame(width: 250)
            .background(Color(.windowBackgroundColor))
        }
        .environment(toolState)
        .environment(project)
        .environment(tool)
        .onAppear {
            toolState.project = project
            toolState.zoomScale = tool.zoomScale
            selectedExportLanguages = Set(project.supportedLanguages)
        }
        .alert("AI Recommendation", isPresented: $showAIResult) {
            Button("Apply Suggestions") {
                AIManager.applyAIRecommendation(to: project, tool: tool)
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(aiMessage)
        }
        .onChange(of: toolState.selectedTargets) { 
            // When a specific language context is selected via targets, sync the project's selected language
            if let firstTarget = toolState.selectedTargets.first, 
               firstTarget.languages.count == 1,
               let context = firstTarget.languages.first {
                project.selectedLanguage = context
            }
        }
        .onChange(of: toolState.zoomScale) {
            tool.zoomScale = toolState.zoomScale
        }
        .background(
            Group {
                Button("") { bringSelectionToFront() }
                    .keyboardShortcut("]", modifiers: [.command])
                Button("") { sendSelectionToBack() }
                    .keyboardShortcut("[", modifiers: [.command])
            }
            .opacity(0)
        )
    }
    
    private func addFrame() {
        let preset = FrameSizePreset.iphone67
        let newFrame = FrameData(name: "Frame \(tool.frames.count + 1)", width: preset.size.width, height: preset.size.height)
        newFrame.x = 0 // Relative position in grid cell
        newFrame.y = 0
        tool.frames.append(newFrame)
        toolState.selectFrame(newFrame.internalId, language: project.selectedLanguage, isGlobal: true)
    }
    
    private func findFrame(in frames: [FrameData], id: UUID) -> FrameData? {
        for frame in frames {
            if frame.internalId == id { return frame }
            if let child = findFrame(in: frame.subFrames, id: id) { return child }
        }
        return nil
    }
    
    private func findElement(in frames: [FrameData], id: UUID) -> (any CanvasElementProtocol)? {
        for frame in frames {
            if let element = frame.allElements.first(where: { $0.internalId == id }) { return element }
            if let child = findElement(in: frame.subFrames, id: id) { return child }
        }
        return nil
    }
    
    private func exportSinglePNG() {
        guard let frameId = toolState.selectedFrames.first,
              let frame = findFrame(in: tool.frames, id: frameId) else { return }
        
        // Use current selected language for single export
        let canvasView = FrameView(frame: frame, language: project.selectedLanguage, zoomScaleOverride: 1.0, isExporting: true)
            .environment(project)
            .environment(tool)
            .environment(ScreenshotToolState()) // Clean state for export
            .environment(\.modelContext, modelContext)
        
        ExportManager.exportToPNG(view: canvasView, frame: .init(x: 0, y: 0, width: frame.width, height: frame.height)) { data in
            guard let data = data else { return }
            saveToFile(data: data, filename: "\(frame.name)_\(project.selectedLanguage).png", allowedTypes: ["png"])
        }
    }
    
    private func batchExportPNG() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = false
        openPanel.canChooseDirectories = true
        openPanel.allowsMultipleSelection = false
        openPanel.canCreateDirectories = true
        openPanel.title = "Select Destination Folder for Batch Export"
        openPanel.prompt = "Export"
        
        openPanel.begin { result in
            if result == .OK, let rootURL = openPanel.url {
                for lang in selectedExportLanguages {
                    let langFolderURL = rootURL.appendingPathComponent(lang)
                    try? FileManager.default.createDirectory(at: langFolderURL, withIntermediateDirectories: true)
                    
                    for frame in tool.frames {
                        let canvasView = FrameView(frame: frame, language: lang, zoomScaleOverride: 1.0, isExporting: true)
                            .environment(project)
                            .environment(tool)
                            .environment(ScreenshotToolState()) // Clean state for export
                            .environment(\.modelContext, modelContext)
                        
                        ExportManager.exportToPNG(view: canvasView, frame: .init(x: 0, y: 0, width: frame.width, height: frame.height)) { data in
                            if let data = data {
                                let fileURL = langFolderURL.appendingPathComponent("\(frame.name).png")
                                try? data.write(to: fileURL)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func bringSelectionToFront() {
        let selectedId = toolState.selectedFrames.first ?? toolState.selectedTargets.first?.id
        guard let id = selectedId else { return }
        
        if let parent = toolState.findParent(of: id, in: tool.frames) {
            parent.bringToFront(id)
        }
    }
    
    private func sendSelectionToBack() {
        let selectedId = toolState.selectedFrames.first ?? toolState.selectedTargets.first?.id
        guard let id = selectedId else { return }
        
        if let parent = toolState.findParent(of: id, in: tool.frames) {
            parent.sendToBack(id)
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
    
    private func utType(for `extension`: String) -> UTType? {
        if `extension` == "png" { return .png }
        if `extension` == "json" { return .json }
        return nil
    }
}
