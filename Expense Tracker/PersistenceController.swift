//
//  PersistenceController.swift
//  Expense Tracker
//
//  Created by golnaz Hassanzade on 3/10/25.
//

import Foundation
import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "ExpenseModel")
        // 👆 این اسم باید با اسم فایل .xcdatamodeld یکی باشه

        if inMemory {
            // برای تست (Unit Test) از حافظه‌ی موقت استفاده می‌کنیم
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("خطا در بارگذاری Core Data: \(error), \(error.userInfo)")
            }
        }
    }

    // برای دسترسی راحت به context
    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    // یک تابع ساده برای ذخیره کردن تغییرات
    func saveContext() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("خطا در ذخیره کانتکست: \(nserror), \(nserror.userInfo)")
            }
        }
    }
}

