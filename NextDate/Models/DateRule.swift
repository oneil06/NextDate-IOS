//
//  DateRule.swift
//  NextDate
//
//  Date calculation rules for events
//

import Foundation

enum DateRuleType: String, Codable {
    case fixed // Fixed date every year (e.g., June 19)
    case nthWeekday // Nth occurrence of a weekday in a month (e.g., last Monday in May)
    case easter // Easter Sunday calculation
    case easterMinus // Days before Easter (e.g., Good Friday = 2 days before)
    case easterPlus // Days after Easter (e.g., Easter Monday = 1 day after)
    case lunarApproximation // Approximate lunar dates (simplified)
}

struct DateRule: Codable {
    var type: DateRuleType
    
    // For fixed dates
    var month: Int?
    var day: Int?
    
    // For nth weekday
    var weekday: Int? // 1 = Sunday, 2 = Monday, etc.
    var nth: Int? // 1 = first, 2 = second, -1 = last, etc.
    
    // For lunar approximation
    var lunarMonth: Int?
    var lunarDay: Int?   
    
    // For Easter-relative dates (days before/after Easter)
    var daysOffset: Int?
    
    // Explicit init to avoid Codable synthesis issues
    init(type: DateRuleType, month: Int?, day: Int?, weekday: Int?, nth: Int?, lunarMonth: Int?, lunarDay: Int?, daysOffset: Int? = nil) {
        self.type = type
        self.month = month
        self.day = day
        self.weekday = weekday
        self.nth = nth
        self.lunarMonth = lunarMonth
        self.lunarDay = lunarDay
        self.daysOffset = daysOffset
    }   
    
    // MARK: - Convenience Initializers
    
    static func fixed(month: Int, day: Int) -> DateRule {
        DateRule(type: .fixed, month: month, day: day, weekday: nil, nth: nil, lunarMonth: nil, lunarDay: nil, daysOffset: nil)
    }
    
    static func nthWeekday(month: Int, weekday: Int, nth: Int) -> DateRule {
        DateRule(type: .nthWeekday, month: month, day: nil, weekday: weekday, nth: nth, lunarMonth: nil, lunarDay: nil, daysOffset: nil)
    }
    
    static func easter() -> DateRule {
        DateRule(type: .easter, month: nil, day: nil, weekday: nil, nth: nil, lunarMonth: nil, lunarDay: nil, daysOffset: nil)
    }
    
    static func easterMinus(days: Int) -> DateRule {
        // days before Easter (e.g., Good Friday = 2, Ash Wednesday = 46)
        DateRule(type: .easterMinus, month: nil, day: nil, weekday: nil, nth: nil, lunarMonth: nil, lunarDay: nil, daysOffset: days)
    }
    
    static func easterPlus(days: Int) -> DateRule {
        // days after Easter (e.g., Easter Monday = 1)
        DateRule(type: .easterPlus, month: nil, day: nil, weekday: nil, nth: nil, lunarMonth: nil, lunarDay: nil, daysOffset: days)
    }
    
    static func lunarApproximation(month: Int, day: Int) -> DateRule {
        DateRule(type: .lunarApproximation, month: month, day: day, weekday: nil, nth: nil, lunarMonth: nil, lunarDay: nil, daysOffset: nil)
    }
}
