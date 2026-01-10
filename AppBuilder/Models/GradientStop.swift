import Foundation
import SwiftData

@available(macOS 14, *)
@Model
class GradientStop {
    var internalId: UUID
    var id: UUID { internalId }
    var colorHex: String
    var offset: Double // 0.0 to 1.0
    
    init(colorHex: String, offset: Double) {
        self.internalId = UUID()
        self.colorHex = colorHex
        self.offset = offset
    }
}
