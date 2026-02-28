//
//  NextDateApp.swift
//  NextDate
//
//  Created by Oniel McCalla on 28/02/2026.
//

import SwiftUI
import CoreData

@main
struct NextDateApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
