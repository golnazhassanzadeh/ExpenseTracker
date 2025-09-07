//
//  ExpenseRowView.swift
//  Expense Tracker
//
//  Created by golnaz Hassanzade on 4/6/25.
//
import SwiftUI

struct ExpenseRowView: View {
    let expense: ExpenseEntity

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title ?? "بدون عنوان")
                    .font(.headline)

                Text(expense.category ?? "دسته‌بندی نشده")
                    .font(.subheadline)
                    .foregroundColor(.white)
            }

            Spacer()

            Text("\(expense.amount, specifier: "%.0f") تومان")
                .font(.headline)
        }
        .padding()
        .background(Color("BackgroundColor"))
        .cornerRadius(12)
        .shadow(radius: 2)

    }
}
struct ExpenseRowView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.shared.container.viewContext
        let sampleExpense = ExpenseEntity(context: context)
        sampleExpense.title = "نمونه هزینه"
        sampleExpense.amount = 75000
        sampleExpense.category = "🍕 غذا"
        sampleExpense.date = Date()

        return ExpenseRowView(expense: sampleExpense)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}



