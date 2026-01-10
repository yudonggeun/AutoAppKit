import Foundation
import SwiftData

@available(macOS 14, *)
@Model
final class Project {
    @Attribute(.unique) var internalId: UUID
    var id: UUID { internalId }
    var name: String
    var bundleId: String?
    var selectedLanguage: String
    var supportedLanguages: [String]
    var baseLanguage: String = "en"
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade)
    var screenshotTools: [ScreenshotToolData] = []
    
    init(name: String, bundleId: String? = nil, selectedLanguage: String = "en", supportedLanguages: [String] = ["en"]) {
        self.internalId = UUID()
        self.name = name
        self.bundleId = bundleId
        self.selectedLanguage = selectedLanguage
        self.supportedLanguages = supportedLanguages
        self.baseLanguage = selectedLanguage // Default base to initially selected
        self.createdAt = Date()
    }
}
