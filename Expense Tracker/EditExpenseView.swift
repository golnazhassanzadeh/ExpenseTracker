import SwiftUI

struct EditExpenseView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ExpenseViewModel
    var expense: ExpenseEntity

    @State private var title: String = ""
    @State private var amount: String = ""
    @State private var category: String = "غیره"
    @State private var selectedDate: Date = Date()

    @Binding var selectedCategory: String
    @Binding var startDate: Date
    @Binding var endDate: Date

    let categories = ["🍕 غذا", "🚕 حمل‌ونقل", "🏠 اجاره", "🎉 تفریح", "🛒 خرید", "دیگر"]
    let shamsiCalendar = Calendar(identifier: .persian)

    var body: some View {
        NavigationView {
            ZStack {
                // گرادیانت پس‌زمینه
                LinearGradient(
                    gradient: Gradient(colors: [Color("BackgroundColor"), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // فرم و ورودی‌ها
                Form {
                    Section(header: Text("عنوان").font(.headline)) {
                        TextField("مثلاً ناهار", text: $title)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(Color(.systemIndigo))
                            .cornerRadius(10)
                            .shadow(radius: 2)
                    }
                    
                    Section(header: Text("مقدار هزینه").font(.headline)) {
                        TextField("مثلاً ۵۰۰۰۰", text: $amount)
                            .keyboardType(.decimalPad)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(Color(.systemIndigo))
                            .cornerRadius(10)
                            .shadow(radius: 2)
                    }
                    
                    Section(header: Text("دسته‌بندی").font(.headline)) {
                        Picker("انتخاب دسته", selection: $category) {
                            ForEach(categories, id: \.self) { category in
                                Text(category)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .padding()
                        .background(Color.white)
                        .foregroundColor(Color(.systemIndigo))
                        .cornerRadius(10)
                        .shadow(radius: 2)
                    }

                    Section(header: Text("تاریخ").font(.headline)) {
                        DatePicker("تاریخ", selection: $selectedDate, displayedComponents: .date)
                            .environment(\.calendar, shamsiCalendar)
                            .environment(\.locale, Locale(identifier: "fa_IR"))
                            .labelsHidden()
                            .padding()
                            .background(Color.white)
                            .cornerRadius(10)
                            .shadow(radius: 2)
                    }
                }
                .padding()
            }
            .navigationTitle("ویرایش هزینه")
            .toolbar{
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("ذخیره") {
                        saveChanges()
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("لغو") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            title = expense.title ?? ""
            amount = String(expense.amount)
            category = expense.category ?? "غیره"
            selectedDate = expense.date ?? Date()
        }
        .onDisappear {
            viewModel.fetchExpenses(
                category: selectedCategory,
                startDate: startDate,
                endDate: endDate
            )
            print(viewModel.expenses.map(\.title))
        }
    }

    func saveChanges() {
        guard let newAmount = Double(amount.convertPersianNumbersToEnglish()) else { return }

        viewModel.updateExpense(
            id: expense.objectID,
            title: title,
            amount: newAmount,
            category: category,
            date: selectedDate
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            viewModel.fetchExpenses(
                category: selectedCategory,
                startDate: startDate,
                endDate: endDate
            )
            dismiss()
        }
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let sampleExpense = ExpenseEntity(context: context)
    sampleExpense.title = "نمونه هزینه"
    sampleExpense.amount = 10000
    sampleExpense.category = "غذا"
    sampleExpense.date = Date()

    @State var previewCategory: String = "کل"
    @State var previewStartDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State var previewEndDate: Date = Date()

    return EditExpenseView(
        viewModel: ExpenseViewModel(context: context),
        expense: sampleExpense,
        selectedCategory: $previewCategory,
        startDate: $previewStartDate,
        endDate: $previewEndDate
    )
}
