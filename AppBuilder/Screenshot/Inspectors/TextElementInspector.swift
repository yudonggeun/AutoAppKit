import SwiftUI

@available(macOS 14, *)
struct TextElementInspector: View {
    @Environment(ScreenshotToolState.self) private var toolState
    @Environment(Project.self) private var project
    
    private var targets: [SelectedTarget] { toolState.selectedTargets }
    
    private var systemFonts: [String] {
        NSFontManager.shared.availableFontFamilies.sorted()
    }
    
    var body: some View {
        Group {
            Section {
                // For text content, we might only want to show it if ONE target is selected, 
                // or show a "Multiple values" placeholder. 
                // But for now, let's assume single selection for content, multiple for style.
                if let first = targets.first?.element as? TextCanvasElement {
                    let lang = project.selectedLanguage
                    TextEditor(text: .init(get: { first.localizedContent[lang] ?? "" }, set: { val in
                        for target in targets {
                            if let textElem = target.element as? TextCanvasElement {
                                for targetLang in target.languages {
                                    textElem.localizedContent[targetLang] = val
                                }
                            }
                        }
                    }))
                    .frame(height: 80)
                    .border(Color.gray.opacity(0.2))
                    
                    if first.localizedContent[lang] == nil && lang != project.baseLanguage {
                        Text("⚠️ Showing fallback from Base Language (\(project.baseLanguage.uppercased()))")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
            } header: {
                Text("Text Content (\(project.selectedLanguage.uppercased()))")
            }
            
            Section("Typography") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Font Family")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Picker("Font", selection: fontBinding) {
                        Text("System").tag("System")
                        ForEach(systemFonts, id: \.self) { font in
                            Text(font).tag(font)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Picker("Alignment", selection: alignmentBinding) {
                        Image(systemName: "text.alignleft").tag("left")
                        Image(systemName: "text.aligncenter").tag("center")
                        Image(systemName: "text.alignright").tag("right")
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
                
                HStack {
                    Text("Size")
                    Spacer()
                    TextField("Size", value: fontSizeBinding, format: .number)
                        .frame(width: 50)
                }
                
                HStack {
                    Text("Line Spacing")
                    Slider(value: lineSpacingBinding, in: -20...100)
                    TextField("", value: lineSpacingBinding, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 40)
                }
                
                // For BackgroundStylePicker, we'll need a specialized multi-binding or just use first
                if let first = targets.first?.element as? TextCanvasElement {
                    BackgroundStylePicker(
                        styleType: .init(get: { first.fontStyleType }, set: { val in
                            for t in targets { (t.element as? TextCanvasElement)?.fontStyleType = val }
                        }),
                        solidColorHex: .init(get: { first.fontColorHex ?? "#000000" }, set: { val in
                            for t in targets { (t.element as? TextCanvasElement)?.fontColorHex = val }
                        }),
                        stops: .init(get: { first.fontGradientStops }, set: { val in
                            for t in targets { (t.element as? TextCanvasElement)?.fontGradientStops = val }
                        })
                    )
                }
            }
        }
    }
    
    // Multi-select bindings
    private var fontBinding: Binding<String> {
        Binding(
            get: { (targets.first?.element as? TextCanvasElement)?.fontName ?? "System" },
            set: { val in for t in targets { (t.element as? TextCanvasElement)?.fontName = val } }
        )
    }
    
    private var alignmentBinding: Binding<String> {
        Binding(
            get: { (targets.first?.element as? TextCanvasElement)?.textAlignment ?? "center" },
            set: { val in for t in targets { (t.element as? TextCanvasElement)?.textAlignment = val } }
        )
    }
    
    private var fontSizeBinding: Binding<Double> {
        Binding(
            get: { (targets.first?.element as? TextCanvasElement)?.fontSize ?? 16 },
            set: { val in for t in targets { (t.element as? TextCanvasElement)?.fontSize = val } }
        )
    }
    
    private var lineSpacingBinding: Binding<Double> {
        Binding(
            get: { (targets.first?.element as? TextCanvasElement)?.lineSpacing ?? 0 },
            set: { val in for t in targets { (t.element as? TextCanvasElement)?.lineSpacing = val } }
        )
    }
}
