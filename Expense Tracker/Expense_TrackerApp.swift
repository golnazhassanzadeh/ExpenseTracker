//
//  Expense_TrackerApp.swift
//  Expense Tracker
//
//  Created by golnaz Hassanzade on 3/4/25.
//

import SwiftUI

@main
struct Expense_TrackerApp: App {
    let persistenceController = PersistenceController.shared
    var body: some Scene {
        WindowGroup {
            ContentView(context: persistenceController.container.viewContext)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
