//
//  NextDateApp.swift
//  NextDate
//
//  Main app entry point
//

import SwiftUI
import SwiftData

@main
struct NextDateApp: App {
    @State private var showLaunchScreen = true
    @State private var showRegionPrompt = false
    @State private var contentViewOpacity: Double = 0
    @State private var dataStore = DataStore.shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Event.self,
            Plan.self,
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
            ZStack {
                // Main content
                ContentView()
                    .opacity(contentViewOpacity)
                
                // Region prompt overlay
                if showRegionPrompt {
                    RegionPromptView(
                        selectedRegion: $dataStore.selectedRegion,
                        isPresented: $showRegionPrompt
                    )
                }
                
                // Launch screen overlay
                if showLaunchScreen {
                    LaunchScreenView(
                        onAnimationComplete: {
                            // Trigger cascade animation
                            dataStore.launchAnimationTrigger += 1
                            
                            // Fade in main content
                            withAnimation(.easeInOut(duration: 0.5)) {
                                contentViewOpacity = 1
                            }
                            
                            // Show region prompt if not shown before
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                showLaunchScreen = false
                                if !dataStore.hasShownRegionPrompt {
                                    showRegionPrompt = true
                                    dataStore.hasShownRegionPrompt = true
                                }
                            }
                        }
                    )
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
