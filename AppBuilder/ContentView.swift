//
//  ContentView.swift
//  AppBuilder
//
//  Created by 유동근 on 1/9/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.createdAt, order: .reverse) private var projects: [Project]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(projects) { project in
                    NavigationLink {
                        ProjectDetailView(project: project)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(project.name)
                                .font(.headline)
                            Text("Created \(project.createdAt, format: .relative(presentation: .named))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: deleteProjects)
            }
            .navigationTitle("App Builder")
            .navigationSplitViewColumnWidth(min: 200, ideal: 250)
            .toolbar {
                ToolbarItem {
                    Button(action: addProject) {
                        Label("New Project", systemImage: "plus")
                    }
                }
            }
        } detail: {
            VStack(spacing: 20) {
                Image(systemName: "square.stack.3d.up")
                    .font(.system(size: 80))
                    .foregroundStyle(.tertiary)
                Text("Select a project to start work")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Button(action: addProject) {
                    Text("Create New Project")
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func addProject() {
        withAnimation {
            let newProject = Project(name: "New App Project")
            modelContext.insert(newProject)
        }
    }

    private func deleteProjects(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(projects[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Project.self, inMemory: true)
}
