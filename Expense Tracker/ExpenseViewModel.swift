import Foundation
import CoreData

import Foundation

struct CategoryData: Identifiable {
    var id = UUID()
    var category: String
    var total: Double
}


class ExpenseViewModel: ObservableObject {
    private let context: NSManagedObjectContext

    @Published var expenses: [ExpenseEntity] = []
    @Published var reloadToken = UUID() // برای مجبور کردن SwiftUI به بازسازی ویو

    init(context: NSManagedObjectContext) {
        self.context = context
        fetchExpenses()
    }

    func fetchExpenses(category: String = "کل", startDate: Date? = nil, endDate: Date? = nil) {
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()

        var predicates: [NSPredicate] = []

        if category != "کل" {
            predicates.append(NSPredicate(format: "category == %@", category))
        }

        if let start = startDate, let end = endDate {
            predicates.append(NSPredicate(format: "date >= %@ AND date <= %@", start as NSDate, end as NSDate))
        }

        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }

        do {
            expenses = try context.fetch(request)
            print("📦 تعداد هزینه‌های دریافت‌شده: \(expenses.count)")
        } catch {
            print("❌ خطا در fetchExpenses: \(error.localizedDescription)")
        }
    }

    func addExpense(title: String, amount: Double, category: String, date: Date) {
        let newExpense = ExpenseEntity(context: context)
        newExpense.id = UUID()
        newExpense.title = title
        newExpense.amount = amount
        newExpense.category = category
        newExpense.date = date

        saveContext()
        fetchExpenses()
    }

    func updateExpense(id: NSManagedObjectID, title: String, amount: Double, category: String, date: Date) {
        do {
            let expenseToUpdate = try context.existingObject(with: id) as? ExpenseEntity

            if let expense = expenseToUpdate {
                expense.title = title
                expense.amount = amount
                expense.category = category
                expense.date = date

                try context.save()
                print("✅ هزینه با موفقیت ویرایش شد.")

                context.refreshAllObjects()
                print("🔄 context.refreshAllObjects() اجرا شد.")

                fetchExpenses()
                reloadToken = UUID() // ⭐️ باعث می‌شه SwiftUI ویو رو مجدد بسازه
            }

        } catch {
            print("❌ خطا در updateExpense: \(error.localizedDescription)")
        }
    }

    func removeExpense(at offsets: IndexSet) {
        for index in offsets {
            context.delete(expenses[index])
        }
        saveContext()
        fetchExpenses()
    }

    func saveContext() {
        do {
            try context.save()
        } catch {
            print("❌ خطا در ذخیره‌سازی: \(error.localizedDescription)")
        }
    }
    func getExpensesPerCategory() -> [CategoryData] {
        var categoryTotals: [String: Double] = [:]
        
        for expense in expenses {
            let category = expense.category ?? "نامشخص"
            categoryTotals[category, default: 0] += expense.amount
        }
        
        return categoryTotals.map { CategoryData(category: $0.key, total: $0.value) }
    }
}

