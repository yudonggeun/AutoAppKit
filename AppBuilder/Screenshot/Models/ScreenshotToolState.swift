import SwiftUI
import SwiftData
import Observation

@available(macOS 14, *)
struct SelectedTarget: Identifiable, Equatable {
    var id: UUID { element.internalId }
    let element: any CanvasElementProtocol
    var languages: Set<String>
    
    static func == (lhs: SelectedTarget, rhs: SelectedTarget) -> Bool {
        lhs.id == rhs.id && lhs.languages == rhs.languages
    }
}

@available(macOS 14, *)
@Observable
class ScreenshotToolState {
    var selectedFrames: Set<UUID> = []
    var selectedTargets: [SelectedTarget] = []
    var zoomScale: Double = 1.0
    var project: Project?
    
    var isElementSelected: Bool { !selectedTargets.isEmpty }
    var isFrameSelected: Bool { !selectedFrames.isEmpty && selectedTargets.isEmpty }
    
    init(project: Project? = nil, zoomScale: Double = 1.0) {
        self.project = project
        self.zoomScale = zoomScale
    }
    
    func selectFrame(_ frameId: UUID, language: String, isGlobal: Bool) {
        selectedTargets = []
        selectedFrames = [frameId]
    }
    
    func selectElement(_ element: any CanvasElementProtocol, language: String, isGlobal: Bool) {
        selectedFrames = []
        guard let project = project else { return }
        
        if isGlobal {
            // Global selection: Select this element ID for ALL supported languages
            selectedTargets = [SelectedTarget(element: element, languages: Set(project.supportedLanguages))]
        } else {
            // Local selection: Select this element ID ONLY for the current language
            selectedTargets = [SelectedTarget(element: element, languages: [language])]
        }
    }
    
    func clearSelection() {
        selectedFrames = []
        selectedTargets = []
    }
    
    func isSelected(elementId: UUID, language: String) -> Bool {
        guard let target = selectedTargets.first(where: { $0.id == elementId }) else { return false }
        return target.languages.contains(language)
    }
    
    func isSelected(frameId: UUID, language: String) -> Bool {
        selectedFrames.contains(frameId)
    }
}
