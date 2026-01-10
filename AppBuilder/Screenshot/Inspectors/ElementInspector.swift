//
//  ElementInspector.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

@available(macOS 14, *)
struct ElementInspector: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ScreenshotToolState.self) private var toolState
    @Environment(Project.self) private var project
    @State private var showingDeleteConfirmation = false
    @State private var isImportingImage = false
    
    var body: some View {
        Group {
            if let firstTarget = toolState.selectedTargets.first {
                Section("Element properties (\(toolState.selectedTargets.count) selected)") {
                    TextField("Description", text: .init(
                        get: { firstTarget.element.desc ?? "" },
                        set: { val in for t in toolState.selectedTargets { t.element.desc = val } }
                    ))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Dimensions")
                            Spacer()
                            if firstTarget.element is TextCanvasElement {
                                Button(action: { toggleAutoSizing() }) {
                                    Text(toolState.selectedTargets.contains(where: { $0.element.width == 0 }) ? "Manual Size" : "Fit Content")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .cornerRadius(4)
                                }
                            }
                        }
                        
                        if firstTarget.element.width != 0 || firstTarget.element.height != 0 {
                            HStack {
                                Text("Width")
                                Spacer()
                                TextField("W", value: widthBinding, format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 60)
                            }
                            HStack {
                                Text("Height")
                                Spacer()
                                TextField("H", value: heightBinding, format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 60)
                            }
                            
                            if let img = firstTarget.element as? ImageCanvasElement {
                                VStack(alignment: .leading, spacing: 4) {
                                    Toggle("Lock Aspect Ratio", isOn: .init(
                                        get: { img.isRatioLocked },
                                        set: { val in for t in toolState.selectedTargets { (t.element as? ImageCanvasElement)?.isRatioLocked = val } }
                                    ))
                                    .font(.caption)
                                    
                                    HStack {
                                        Text("Corner Radius")
                                            .font(.caption)
                                        Slider(value: .init(
                                            get: { img.cornerRadius },
                                            set: { val in for t in toolState.selectedTargets { (t.element as? ImageCanvasElement)?.cornerRadius = val } }
                                        ), in: 0...100)
                                        TextField("", value: .init(
                                            get: { img.cornerRadius },
                                            set: { val in for t in toolState.selectedTargets { (t.element as? ImageCanvasElement)?.cornerRadius = val } }
                                        ), format: .number)
                                            .textFieldStyle(.roundedBorder)
                                            .frame(width: 40)
                                    }
                                }
                            }
                        } else {
                            Text("Auto-sizing enabled (Fit Content)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .italic()
                        }
                    }
                }
                
                // Polymorphic Inspectors
                if firstTarget.element is TextCanvasElement {
                    TextElementInspector()
                } else if firstTarget.element is ImageCanvasElement {
                    ImageElementInspector(
                        isImportingImage: $isImportingImage,
                        generateAIImage: { generateAIImage() },
                        handleImageImport: { result in handleImageImport(result) }
                    )
                    .fileImporter(isPresented: $isImportingImage, allowedContentTypes: [.image]) { result in
                        handleImageImport(result)
                    }
                }
                
                Section("Actions") {
                    Button(role: .destructive, action: { showingDeleteConfirmation = true }) {
                        Label("Delete Selected", systemImage: "trash")
                    }
                    .foregroundColor(.red)
                }
            }
        }
        .confirmationDialog("Delete Elements?", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) { deleteSelected() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete the selected elements? This action cannot be undone.")
        }
    }
    
    // Selection-aware bindings
    private var widthBinding: Binding<Double> {
        Binding(
            get: { toolState.selectedTargets.first?.element.width ?? 0 },
            set: { val in
                for t in toolState.selectedTargets {
                    let elem = t.element
                    if let img = elem as? ImageCanvasElement, img.isRatioLocked, let ratio = img.imageAspectRatio, ratio > 0 {
                        img.width = val
                        img.height = val / ratio
                    } else {
                        elem.width = val
                    }
                    elem.storedWidth = elem.width
                }
            }
        )
    }
    
    private var heightBinding: Binding<Double> {
        Binding(
            get: { toolState.selectedTargets.first?.element.height ?? 0 },
            set: { val in
                for t in toolState.selectedTargets {
                    let elem = t.element
                    if let img = elem as? ImageCanvasElement, img.isRatioLocked, let ratio = img.imageAspectRatio, ratio > 0 {
                        img.height = val
                        img.width = val * ratio
                    } else {
                        elem.height = val
                    }
                    elem.storedHeight = elem.height
                }
            }
        )
    }
    
    private func toggleAutoSizing() {
        for t in toolState.selectedTargets {
            let elem = t.element
            if elem.width == 0 && elem.height == 0 {
                elem.width = elem.storedWidth
                elem.height = elem.storedHeight
            } else {
                elem.storedWidth = elem.width
                elem.storedHeight = elem.height
                elem.width = 0
                elem.height = 0
            }
        }
    }
    
    private func handleImageImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            
            if let data = try? Data(contentsOf: url), let image = NSImage(data: data) {
                let lang = project.selectedLanguage
                for t in toolState.selectedTargets {
                    if let img = t.element as? ImageCanvasElement {
                        for targetLang in t.languages {
                            img.localizedImageData[targetLang] = data
                        }
                        let width = image.size.width
                        let height = image.size.height
                        img.imageAspectRatio = height > 0 ? width / height : 1.0
                        img.width = width / 2
                        img.height = (height > 0 ? (img.width / (width / height)) : height)
                        img.storedWidth = img.width
                        img.storedHeight = img.height
                        img.desc = url.lastPathComponent
                    }
                }
            }
        case .failure(let error):
            print("Import failed: \(error.localizedDescription)")
        }
    }
    
    private func deleteSelected() {
        showingDeleteConfirmation = false
        for t in toolState.selectedTargets {
            if let frame = t.element.frameData {
                if let textElem = t.element as? TextCanvasElement {
                    frame.textElements.removeAll { $0.internalId == textElem.internalId }
                } else if let imageElem = t.element as? ImageCanvasElement {
                    frame.imageElements.removeAll { $0.internalId == imageElem.internalId }
                }
            }
            if let model = t.element as? any PersistentModel {
                modelContext.delete(model)
            }
        }
        toolState.clearSelection()
    }
    
    private func generateAIImage() {
        let symbols = ["sun.max.fill", "moon.stars.fill", "cloud.rain.fill", "bolt.fill", "leaf.fill"]
        let symbol = symbols.randomElement()
        for t in toolState.selectedTargets {
            if let img = t.element as? ImageCanvasElement {
                img.imageAssetPath = symbol
                img.desc = "AI Generated"
                img.imageData = nil
                img.imageAspectRatio = nil
            }
        }
    }
}
