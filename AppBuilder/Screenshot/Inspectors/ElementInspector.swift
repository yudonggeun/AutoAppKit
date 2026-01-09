//
//  ElementInspector.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ElementInspector: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var element: CanvasElement
    var project: Project
    @Binding var selectedFrameId: String?
    @Binding var selectedElementId: String?
    @State private var showingDeleteConfirmation = false
    @State private var isImportingImage = false
    @State private var fontSearchText = ""
    
    private var systemFonts: [String] {
        NSFontManager.shared.availableFontFamilies.sorted()
    }
    
    var body: some View {
        Group {
            Section("Element properties") {
                TextField("Description", text: .init(get: { element.desc ?? "" }, set: { element.desc = $0 }))
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Dimensions")
                        Spacer()
                        if element.type == ElementType.text.rawValue {
                            Button(action: {
                                if element.width == 0 && element.height == 0 {
                                    element.width = element.storedWidth
                                    element.height = element.storedHeight
                                } else {
                                    element.storedWidth = element.width
                                    element.storedHeight = element.height
                                    element.width = 0
                                    element.height = 0
                                }
                            }) {
                                Text(element.width == 0 && element.height == 0 ? "Manual Size" : "Fit Content")
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(4)
                            }
                        }
                    }
                    
                    if element.width != 0 || element.height != 0 {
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
                        
                        if element.type == ElementType.image.rawValue {
                            Toggle("Lock Aspect Ratio", isOn: $element.isRatioLocked)
                                .font(.caption)
                        }
                    } else {
                        Text("Auto-sizing enabled (Fit Content)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
            
            if element.type == ElementType.text.rawValue {
                Section("Text Content (\(project.selectedLanguage.uppercased()))") {
                    TextEditor(text: .init(get: { element.localizedContent[project.selectedLanguage] ?? "" }, set: { element.localizedContent[project.selectedLanguage] = $0 }))
                        .frame(height: 80)
                        .border(Color.gray.opacity(0.2))
                }
                
                Section("Typography") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Font Family")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Picker("Font", selection: .init(get: { element.fontName ?? "System" }, set: { element.fontName = $0 })) {
                            Text("System").tag("System")
                            ForEach(systemFonts, id: \.self) { font in
                                Text(font).tag(font)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack {
                        Text("Size")
                        Spacer()
                        TextField("Size", value: Binding<Double>(get: { element.fontSize ?? 16 }, set: { element.fontSize = $0 }), format: .number)
                            .frame(width: 50)
                    }
                    
                    BackgroundStylePicker(
                        styleType: $element.fontStyleType,
                        solidColorHex: $element.fontColorHex,
                        stops: $element.fontGradientStops
                    )
                }
            } else if element.type == ElementType.image.rawValue {
                Section("Image Source") {
                    VStack(alignment: .leading, spacing: 8) {
                        Button(action: { isImportingImage = true }) {
                            Label("Import External Image", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        
                        if element.imageData != nil {
                            Text("External image loaded")
                                .font(.caption)
                                .foregroundColor(.green)
                            
                            Button("Clear External Image") {
                                element.imageData = nil
                                element.imageAspectRatio = nil
                            }
                            .font(.caption)
                            .foregroundColor(.red)
                        } else {
                            TextField("SF Symbol Name", text: .init(get: { element.imageAssetPath ?? "photo" }, set: { element.imageAssetPath = $0 }))
                        }
                        
                        Button(action: { generateAIImage() }) {
                            Label("Request AI Image", systemImage: "sparkles.rectangle.stack")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .fileImporter(isPresented: $isImportingImage, allowedContentTypes: [.image]) { result in
                    handleImageImport(result)
                }
            }
            
            Section("Actions") {
                Button(role: .destructive, action: { showingDeleteConfirmation = true }) {
                    Label("Delete Element", systemImage: "trash")
                }
                .foregroundColor(.red)
            }
        }
        .confirmationDialog("Delete Element?", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                deleteElement()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this element? This action cannot be undone.")
        }
    }
    
    private var widthBinding: Binding<Double> {
        Binding(
            get: { element.width },
            set: { newValue in
                if element.isRatioLocked, let ratio = element.imageAspectRatio, ratio > 0 {
                    element.width = newValue
                    element.height = newValue / ratio
                } else {
                    element.width = newValue
                }
                element.storedWidth = element.width
            }
        )
    }
    
    private var heightBinding: Binding<Double> {
        Binding(
            get: { element.height },
            set: { newValue in
                if element.isRatioLocked, let ratio = element.imageAspectRatio, ratio > 0 {
                    element.height = newValue
                    element.width = newValue * ratio
                } else {
                    element.height = newValue
                }
                element.storedHeight = element.height
            }
        )
    }
    
    private func handleImageImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            
            if let data = try? Data(contentsOf: url), let image = NSImage(data: data) {
                element.imageData = data
                let width = image.size.width
                let height = image.size.height
                element.imageAspectRatio = height > 0 ? width / height : 1.0
                element.width = width / 2 // Default to half size for UI
                element.height = (height > 0 ? (element.width / (width / height)) : height)
                element.storedWidth = element.width
                element.storedHeight = element.height
                element.desc = url.lastPathComponent
            }
        case .failure(let error):
            print("Import failed: \(error.localizedDescription)")
        }
    }
    
    private func deleteElement() {
        showingDeleteConfirmation = false
        selectedElementId = nil
        selectedFrameId = nil
        
        if let frame = element.frameData {
            frame.elements.removeAll { $0.id == element.id }
        }
        modelContext.delete(element)
    }
    
    private func generateAIImage() {
        let symbols = ["sun.max.fill", "moon.stars.fill", "cloud.rain.fill", "bolt.fill", "leaf.fill"]
        element.imageAssetPath = symbols.randomElement()
        element.desc = "AI Generated Image"
        element.imageData = nil
        element.imageAspectRatio = nil
    }
}
