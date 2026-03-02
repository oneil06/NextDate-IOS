//
//  DateRuleEngine.swift
//  NextDate
//
//  Calculates dates based on various holiday rules
//

import Foundation

class DateRuleEngine {
    static let shared = DateRuleEngine()
    private let calendar = Calendar.current
    
    private init() {}
    
    // MARK: - Main Calculation
    
    func calculateNextOccurrence(for rule: DateRule, from date: Date = Date()) -> Date? {
        let currentYear = calendar.component(.year, from: date)
        
        // Try current year first
        if let dateThisYear = calculateDate(for: rule, year: currentYear) {
            // If the date has passed, get next year's date
            let startOfToday = calendar.startOfDay(for: date)
            if dateThisYear >= startOfToday {
                return dateThisYear
            }
        }
        
        // Try next year
        return calculateDate(for: rule, year: currentYear + 1)
    }
    
    func calculateDate(for rule: DateRule, year: Int) -> Date? {
        switch rule.type {
        case .fixed:
            return calculateFixedDate(rule: rule, year: year)
        case .nthWeekday:
            return calculateNthWeekday(rule: rule, year: year)
        case .easter:
            return calculateEaster(year: year)
        case .easterMinus:
            return calculateEasterOffset(year: year, days: rule.daysOffset ?? 0, after: false)
        case .easterPlus:
            return calculateEasterOffset(year: year, days: rule.daysOffset ?? 0, after: true)
        case .lunarApproximation:
            return calculateLunarApproximation(rule: rule, year: year)
        }
    }
    
    // MARK: - Fixed Date
    
    private func calculateFixedDate(rule: DateRule, year: Int) -> Date? {
        guard let month = rule.month, let day = rule.day else { return nil }
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return calendar.date(from: components)
    }
    
    // MARK: - Nth Weekday
    
    private func calculateNthWeekday(rule: DateRule, year: Int) -> Date? {
        guard let month = rule.month,
              let weekday = rule.weekday,
              let nth = rule.nth else { return nil }
        
        var components = DateComponents()
        components.year = year
        components.month = month
        
        if nth > 0 {
            // First, second, third, fourth occurrence
            components.weekday = weekday
            components.weekdayOrdinal = nth
            return calendar.date(from: components)
        } else {
            // Last occurrence
            // Find the first day of next month, then go back to find the last weekday
            var nextMonthComponents = DateComponents()
            nextMonthComponents.year = year
            nextMonthComponents.month = month + 1
            nextMonthComponents.day = 1
            
            guard let firstOfNextMonth = calendar.date(from: nextMonthComponents) else { return nil }
            guard let lastDayOfMonth = calendar.date(byAdding: .day, value: -1, to: firstOfNextMonth) else { return nil }
            
            // Find the last occurrence of the weekday
            var date = lastDayOfMonth
            while calendar.component(.weekday, from: date) != weekday {
                guard let previousDay = calendar.date(byAdding: .day, value: -1, to: date) else { return nil }
                date = previousDay
            }
            return date
        }
    }
    
    // MARK: - Easter Calculation (Anonymous Gregorian algorithm)
    
    private func calculateEaster(year: Int) -> Date? {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return calendar.date(from: components)
    }
    
    // MARK: - Easter Offset Calculation (for Good Friday, Easter Monday, Ash Wednesday)
    
    private func calculateEasterOffset(year: Int, days: Int, after: Bool) -> Date? {
        guard let easterDate = calculateEaster(year: year) else { return nil }
        
        let offset = after ? days : -days
        return calendar.date(byAdding: .day, value: offset, to: easterDate)
    }
    
    // MARK: - Lunar Approximation
    
    private func calculateLunarApproximation(rule: DateRule, year: Int) -> Date? {
        // Simplified lunar approximation - in a real app, use astronomical calculations
        // For now, use fixed dates that roughly correspond to lunar calendar
        guard let month = rule.month, let day = rule.day else { return nil }
        
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        
        // Add small offset based on year to simulate lunar drift (simplified)
        let lunarOffset = (year % 3) - 1
        if let baseDate = calendar.date(from: components) {
            return calendar.date(byAdding: .day, value: lunarOffset, to: baseDate)
        }
        return nil
    }
    
    // MARK: - Helper Methods
    
    func getDayName(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
    
    func formatDate(_ date: Date, style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
