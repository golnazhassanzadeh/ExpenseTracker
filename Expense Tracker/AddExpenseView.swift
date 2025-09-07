import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) var dismiss  // برای بستن صفحه
    @ObservedObject var viewModel: ExpenseViewModel  // گرفتن ViewModel از ContentView
    
    @State private var title = ""  // عنوان هزینه
    @State private var amount = ""  // مقدار هزینه (به‌صورت رشته)
    @State private var category = ""  // دسته‌بندی هزینه
    
    let categories = ["🍕 غذا", "🚕 حمل‌ونقل", "🏠 اجاره", "🎉 تفریح", "🛒 خرید", "دیگر"]
    
    var body: some View {
        NavigationView {
            ZStack {
                // پس‌زمینه گرادیانت
                LinearGradient(
                    gradient: Gradient(colors: [Color("BackgroundColor"), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                // فرم افزودن هزینه
                Form {
                    Section(header: Text("عنوان هزینه").font(.headline)) {
                        TextField("مثلاً ناهار", text: $title)
                    }
                    
                    Section(header: Text("مقدار هزینه").font(.headline)) {
                        TextField("مثلاً ۲۰۰,۰۰۰", text: $amount)
                            .keyboardType(.decimalPad)
                    }
                    
                    Section(header: Text("دسته‌بندی").font(.headline)) {
                        Picker("انتخاب دسته", selection: $category) {
                            ForEach(categories, id: \.self) { category in
                                Text(category)
                            }
                        }
                        .pickerStyle(InlinePickerStyle())
                    }
                }
                .background(Color.white.opacity(0.3)) // پس‌زمینه برای فرم
                .cornerRadius(15)
                .padding()
                .navigationTitle("افزودن هزینه")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("ذخیره") {
                            let englishAmount = amount.convertPersianNumbersToEnglish()
                            if let amountValue = Double(englishAmount), !title.isEmpty, !category.isEmpty {
                                viewModel.addExpense(title: title, amount: amountValue, category: category, date:Date())
                                viewModel.saveContext()
                                dismiss()
                            }
                        }
                    }
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("لغو") {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let mockContext = PersistenceController.shared.container.viewContext
    return AddExpenseView(viewModel: ExpenseViewModel(context: mockContext))
}
