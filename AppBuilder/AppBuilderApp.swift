//
//  AppBuilderApp.swift
//  AppBuilder
//
//  Created by 유동근 on 1/9/26.
//

import SwiftUI
import SwiftData

@main
struct AppBuilderApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Project.self,
            ScreenshotToolData.self,
            FrameData.self,
            TextCanvasElement.self,
            ImageCanvasElement.self,
            GradientStop.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
