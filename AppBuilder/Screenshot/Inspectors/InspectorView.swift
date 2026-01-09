//
//  InspectorView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI

struct InspectorView: View {
    var selection: SelectionType
    var project: Project
    @Binding var selectedFrameId: String?
    @Binding var selectedElementId: String?
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        List {
            switch selection {
            case .frame(let frame):
                FrameInspector(frame: frame, project: project, selectedFrameId: $selectedFrameId, selectedElementId: $selectedElementId)
            case .element(let element):
                ElementInspector(element: element, project: project, selectedFrameId: $selectedFrameId, selectedElementId: $selectedElementId)
            }
        }
        .listStyle(.sidebar)
    }
}
