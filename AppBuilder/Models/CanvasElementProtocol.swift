import SwiftUI

@available(macOS 14, *)
protocol CanvasElementProtocol: AnyObject {
    var internalId: UUID { get set }
    var desc: String? { get set }
    var type: String { get }
    var x: Double { get set }
    var y: Double { get set }
    var width: Double { get set }
    var height: Double { get set }
    var zIndex: Int { get set }
    var storedWidth: Double { get set }
    var storedHeight: Double { get set }
    var frameData: FrameData? { get set }
    
    @MainActor
    func render(language: String, baseLanguage: String) -> AnyView
}
