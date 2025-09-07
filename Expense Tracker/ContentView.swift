import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var context
    @StateObject var viewModel: ExpenseViewModel
    
    init(context: NSManagedObjectContext) {
        _viewModel = StateObject(wrappedValue: ExpenseViewModel(context: context))
    }
    
    @State private var selectedCategory: String = "کل"
    @State private var startDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var endDate: Date = Date()
    @State private var editingExpense: ExpenseEntity?
    @State private var searchText: String = ""
    
    let categories = ["🍕 غذا", "🚕 حمل‌ونقل", "🏠 اجاره", "🎉 تفریح", "🛒 خرید", "دیگر", "کل"]
    let shamsiCalendar = Calendar(identifier: .persian)
    
    var adjustedEndDate: Date {
        Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: endDate) ?? endDate
    }
    
    var totalExpense: Double {
        viewModel.expenses.reduce(0) { $0 + $1.amount }
    }
    
    // MARK: - NavigationLink Label as computed property
    private var chartButton: some View {
        NavigationLink(destination: ExpenseChartView(data: viewModel.getExpensesPerCategory())) {
            HStack {
                Image(systemName: "chart.pie.fill")
                Text("نمایش نمودار دایره‌ای")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray5))
            .foregroundColor(Color(.systemGray))
            .cornerRadius(12)
        }
    }
    
    var body: some View {
            NavigationView {
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [Color("BackgroundColor"), Color.white]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                VStack {
                    // دسته‌بندی
                    Picker("دسته‌بندی", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    .pickerStyle(NavigationLinkPickerStyle())
                    .padding(.horizontal)
                    
                    // بازه زمانی
                    HStack {
                        DatePicker("از", selection: $startDate, displayedComponents: .date)
                        DatePicker("تا", selection: $endDate, displayedComponents: .date)
                    }
                    .environment(\.calendar, shamsiCalendar)
                    .environment(\.locale, Locale(identifier: "fa_IR"))
                    .padding(.horizontal)
                    
                    // سرچ
                    TextField("جستجو بر اساس عنوان...", text: $searchText)
                        .padding(10)
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    
                    
                    // لیست هزینه‌ها
                    FilteredExpenseList(
                        expenses: viewModel.expenses.filter { searchText.isEmpty || ($0.title?.localizedCaseInsensitiveContains(searchText) ?? false) },
                        onEdit: { expense in editingExpense = expense },
                        onDelete: { indexSet in viewModel.removeExpense(at: indexSet) }
                    )
                    .id(viewModel.reloadToken)//اجبار به رفرش کامل
                    .sheet(item: $editingExpense) { expense in
                        EditExpenseView(
                            viewModel: viewModel,
                            expense: expense,
                            selectedCategory: $selectedCategory,
                            startDate: $startDate,
                            endDate: $endDate
                        )
                    }
                    
                    // جمع کل
                    HStack {
                        Text("جمع کل:")
                            .font(.headline)
                            .foregroundColor(Color(.systemGray))
                        Spacer()
                        Text("\(totalExpense, specifier: "%.0f") تومان")
                            .font(.headline)
                            .bold()
                            .foregroundColor(Color(.systemGray))
                    }
                    .padding()
                    .background(Color(.systemGray5))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // دکمه نمودار
                    chartButton
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    Spacer()
                }
                .navigationTitle("مدیریت هزینه‌ها")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        NavigationLink(destination: AddExpenseView(viewModel: viewModel)) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(Color("AccentColor"))
                        }
                    }
                }
                .onAppear {
                    viewModel.fetchExpenses(category: selectedCategory, startDate: startDate, endDate: adjustedEndDate)
                }
                .onChange(of: selectedCategory) { _, _ in
                    viewModel.fetchExpenses(category: selectedCategory, startDate: startDate, endDate: adjustedEndDate)
                }
                .onChange(of: startDate) { _, _ in
                    viewModel.fetchExpenses(category: selectedCategory, startDate: startDate, endDate: adjustedEndDate)
                }
                .onChange(of: endDate) { _, _ in
                    viewModel.fetchExpenses(category: selectedCategory, startDate: startDate, endDate: adjustedEndDate)
                }
            }
        }
    }
}
struct FilteredExpenseList: View {
    let expenses: [ExpenseEntity]
    let onEdit: (ExpenseEntity) -> Void
    let onDelete: (IndexSet) -> Void

    var body: some View {
        List {
            ForEach(expenses) { expense in
                ExpenseRowView(expense: expense)
                    .onTapGesture { onEdit(expense) }
            }
            .onDelete(perform: onDelete)
        }
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    return ContentView(context: context)
        .preferredColorScheme(.light)
}
#Preview {
    let context = PersistenceController.shared.container.viewContext
    return ContentView(context: context)
        .preferredColorScheme(.dark)
}
