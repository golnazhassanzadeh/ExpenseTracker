//
//  ExpenseChartView.swift
//  Expense Tracker
//
//  Created by golnaz Hassanzade on 4/19/25.
//

import SwiftUI
import Charts

struct ExpenseChartView: View {
    let data: [CategoryData]
    
    // جمع کل برای محاسبه درصد
    var totalAmount: Double {
        data.reduce(0) { $0 + $1.total }
    }
    
    var body: some View {
        Chart(data) { item in
            SectorMark(
                angle: .value("مقدار", item.total),
                innerRadius: .ratio(0.5),
                angularInset: 1
            )
            .foregroundStyle(by: .value("دسته‌بندی", item.category))
            .annotation(position: .overlay) {
                if item.total > 1000000 { // فقط دسته‌های بزرگ نمایش داده بشن
                    VStack(spacing: 2) {
                        Text(item.category)
                            .font(.caption2)
                            .foregroundColor(.white)
                        Text("\(Int((item.total / totalAmount) * 100))٪")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .chartLegend(.visible)
        .frame(height: 300)
        .padding()
        .navigationTitle("نمودار هزینه‌ها")
    }
}




#Preview {
    let sampleData = [
        CategoryData(category: "🍕 غذا", total: 2000000),
        CategoryData(category: "🎉 تفریح", total: 1500000),
        CategoryData(category: "🛒 خرید", total: 100000)
    ]
    return ExpenseChartView(data: sampleData)
}

