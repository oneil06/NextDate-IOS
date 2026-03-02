//
//  ContentView.swift
//  NextDate
//
//  Main tab view controller
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Events Tab
            EventsListView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Events")
                }
                .tag(0)
            
            // Plans Tab
            PlansView()
                .tabItem {
                    Image(systemName: "briefcase")
                    Text("Plans")
                }
                .tag(1)
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
                .tag(2)
        }
        .tint(AppColors.accentRed)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Event.self, Plan.self], inMemory: true)
}
