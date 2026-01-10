import SwiftUI

@available(macOS 14, *)
struct ImageElementInspector: View {
    @Environment(ScreenshotToolState.self) private var toolState
    @Environment(Project.self) private var project
    
    private var targets: [SelectedTarget] { toolState.selectedTargets }
    @Binding var isImportingImage: Bool
    var generateAIImage: () -> Void
    var handleImageImport: (Result<URL, Error>) -> Void
    
    var body: some View {
        Section("Image Source (\(project.selectedLanguage.uppercased()))") {
            VStack(alignment: .leading, spacing: 8) {
                Button(action: { isImportingImage = true }) {
                    Label("Import Localized Image", systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
                if let first = targets.first?.element as? ImageCanvasElement {
                    let lang = project.selectedLanguage
                    let currentImageData = first.localizedImageData[lang]
                    
                    if currentImageData != nil {
                        Text("Localized image loaded for \(lang.uppercased())")
                            .font(.caption)
                            .foregroundColor(.green)
                        
                        Button("Clear Localized Image") {
                            for t in targets {
                                (t.element as? ImageCanvasElement)?.localizedImageData[lang] = nil
                            }
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                    } else {
                        if lang != project.baseLanguage && first.localizedImageData[project.baseLanguage] != nil {
                            Text("💡 Falling back to Base Image (\(project.baseLanguage.uppercased()))")
                                .font(.caption2)
                                .foregroundColor(.blue)
                        }
                        
                        TextField("SF Symbol Name", text: .init(
                            get: { first.localizedImageAssetPaths[lang] ?? "" },
                            set: { val in
                                for t in targets {
                                    if let imgElem = t.element as? ImageCanvasElement {
                                        for targetLang in t.languages {
                                            imgElem.localizedImageAssetPaths[targetLang] = val
                                        }
                                    }
                                }
                            }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }
                    
                    Button(action: { generateAIImage() }) {
                        Label("Request AI Image", systemImage: "sparkles.rectangle.stack")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    
                    Divider()
                    Text("Common/Fallback Path (Legacy)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    TextField("Global SF Symbol", text: .init(
                        get: { first.imageAssetPath ?? "photo" },
                        set: { val in for t in targets { (t.element as? ImageCanvasElement)?.imageAssetPath = val } }
                    ))
                    .textFieldStyle(.roundedBorder)
                    .font(.caption)
                }
            }
        }
    }
}
