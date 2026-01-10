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
    
    // MARK: - Hierarchy Management
    
    func findParent(of childId: UUID, in frames: [FrameData]) -> FrameData? {
        for frame in frames {
            if frame.allChildren.contains(where: { $0.id == childId }) {
                return frame
            }
            if let result = findParent(of: childId, in: frame.subFrames) {
                return result
            }
        }
        return nil
    }
    
    func move(childId: UUID, to newParent: FrameData) {
        guard let project = project else { return }
        // Find existing parent
        let allTopLevel = project.screenshotTools.flatMap { $0.frames }
        guard let oldParent = findParent(of: childId, in: allTopLevel) else { return }
        
        // Find the item
        let member = oldParent.allChildren.first(where: { $0.id == childId })
        
        guard let member = member else { return }
        
        // Remove from old parent
        switch member {
        case .frame(let sf):
            oldParent.subFrames.removeAll { $0.internalId == childId }
            newParent.subFrames.append(sf)
            sf.parentFrame = newParent
        case .element(let element):
            if let el = element as? TextCanvasElement {
                oldParent.textElements.removeAll { $0.internalId == childId }
                newParent.textElements.append(el)
                el.frameData = newParent
            } else if let el = element as? ImageCanvasElement {
                oldParent.imageElements.removeAll { $0.internalId == childId }
                newParent.imageElements.append(el)
                el.frameData = newParent
            }
        }
        
        oldParent.normalizeZIndices()
        newParent.normalizeZIndices()
    }
}
