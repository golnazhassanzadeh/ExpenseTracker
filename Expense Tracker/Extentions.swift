//
//  Extentions.swift
//  Expense Tracker
//
//  Created by golnaz Hassanzade on 3/5/25.
//


import Foundation

extension String {
    func convertPersianNumbersToEnglish() -> String {
        let map: [Character: Character] = [
            "۰": "0", "۱": "1", "۲": "2", "۳": "3", "۴": "4",
            "۵": "5", "۶": "6", "۷": "7", "۸": "8", "۹": "9"
        ]
        return self.map { map[$0].map(String.init) ?? String($0) }.joined()
    }
}

