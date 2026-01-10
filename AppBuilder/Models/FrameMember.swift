import Foundation

@available(macOS 14, *)
enum FrameMember: Identifiable, Hashable {
    case frame(FrameData)
    case element(any CanvasElementProtocol)
    
    var id: UUID {
        switch self {
        case .frame(let frame): return frame.internalId
        case .element(let element): return element.internalId
        }
    }
    
    var zIndex: Int {
        switch self {
        case .frame(let frame): return frame.zIndex
        case .element(let element): return element.zIndex
        }
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: FrameMember, rhs: FrameMember) -> Bool {
        lhs.id == rhs.id
    }
}
