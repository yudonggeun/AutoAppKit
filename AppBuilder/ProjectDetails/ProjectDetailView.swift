//
//  ProjectDetailView.swift
//  AppBuilder
//
//  Created by AppBuilder AI on 1/9/26.
//

import SwiftUI
import SwiftData

struct ProjectDetailView: View {
    @Bindable var project: Project
    @Environment(\.modelContext) private var modelContext
    
    @State private var selectedToolId: AnyHashable?
    
    var body: some View {
        NavigationStack {
            TabView(selection: $selectedToolId) {
                ForEach(project.screenshotTools) { tool in
                    ScreenshotToolView(tool: tool, project: project)
                        .tabItem {
                            Label(tool.title, systemImage: "macwindow")
                        }
                        .tag(tool.internalId as AnyHashable)
                }
                
                // Placeholder for adding new tools
                VStack {
                    Button(action: addScreenshotTool) {
                        Label("Add Screenshot Tool", systemImage: "plus.app")
                            .font(.title)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .tabItem {
                    Label("Add Tool", systemImage: "plus")
                }
                .tag("add_tool")
            }
            .navigationTitle(project.name)
            .toolbar {
                ToolbarItem {
                    LanguageSwitcher(project: project)
                }
            }
        }
    }
    
    private func addScreenshotTool() {
        let newTool = ScreenshotToolData(title: "Screenshot Tool \(project.screenshotTools.count + 1)")
        project.screenshotTools.append(newTool)
        selectedToolId = newTool.internalId
    }
}

struct LanguageSwitcher: View {
    @Bindable var project: Project
    @State private var showManager = false
    
    var body: some View {
        Menu {
            ForEach(project.supportedLanguages, id: \.self) { lang in
                Button(action: { project.selectedLanguage = lang }) {
                    HStack {
                        Text(lang.uppercased())
                        if project.selectedLanguage == lang {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
            Divider()
            Button(action: { showManager = true }) {
                Label("Manage Languages...", systemImage: "gearshape")
            }
        } label: {
            Label(project.selectedLanguage.uppercased(), systemImage: "globe")
        }
        .sheet(isPresented: $showManager) {
            LanguageManagerView(project: project)
        }
    }
}


