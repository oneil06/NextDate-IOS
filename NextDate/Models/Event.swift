//
//  Event.swift
//  NextDate
//
//  Event model for holidays and observances
//

import Foundation
import SwiftData

@Model
class Event {
    @Attribute(.unique) var id: String
    var name: String
    var regionCodes: [String] // Array of region codes
    var categoryRaw: String
    var isDayOff: Bool
    var dateRuleData: Data? // Encoded DateRule
    var explanation: String
    var ruleDescription: String
    var stabilityTypeRaw: String
    var notificationEnabled: Bool
    
    // Stored property for regions string representation
    var regionsString: String
    
    // Cached computed date for current year
    var nextOccurrence: Date?
    
    @MainActor init(
        id: String,
        name: String,
        regions: [Region],
        category: EventCategory,
        isDayOff: Bool,
        dateRule: DateRule,
        explanation: String,
        ruleDescription: String,
        stabilityType: StabilityType,
        notificationEnabled: Bool = false
    ) {
        self.id = id
        self.name = name
        self.regionCodes = regions.map { $0.rawValue }
        self.regionsString = regions.map { $0.flag }.joined(separator: " ")
        self.categoryRaw = category.rawValue
        self.isDayOff = isDayOff
        self.explanation = explanation
        self.ruleDescription = ruleDescription
        self.stabilityTypeRaw = stabilityType.rawValue
        self.notificationEnabled = notificationEnabled
        
        // Encode date rule
        let encoder = JSONEncoder()
        self.dateRuleData = try? encoder.encode(dateRule)
        
        // Compute next occurrence
        self.nextOccurrence = DateRuleEngine.shared.calculateNextOccurrence(for: dateRule, from: Date())
    }
    
    // MARK: - Computed Properties
    
    var regions: [Region] {
        regionCodes.compactMap { Region(rawValue: $0) }
    }
    
    var regionsDisplay: String {
        regionsString
    }
    
    var category: EventCategory {
        EventCategory(rawValue: categoryRaw) ?? .observance
    }
    
    var stabilityType: StabilityType {
        StabilityType(rawValue: stabilityTypeRaw) ?? .fixed
    }
    
    @MainActor var dateRule: DateRule? {
        guard let data = dateRuleData else { return nil }
        let decoder = JSONDecoder()
        return try? decoder.decode(DateRule.self, from: data)
    }
    
    // MARK: - Date Calculations
    
    @MainActor func getDate(forYear year: Int) -> Date? {
        guard let rule = dateRule else { return nil }
        return DateRuleEngine.shared.calculateDate(for: rule, year: year)
    }
    
    @MainActor func getForecast() -> [(year: Int, date: Date)] {
        let currentYear = Calendar.current.component(.year, from: Date())
        var forecast: [(Int, Date)] = []
        
        for year in currentYear...(currentYear + 4) {
            if let date = getDate(forYear: year) {
                forecast.append((year, date))
            }
        }
        
        return forecast
    }
    
    // MARK: - Countdown Calculations
    
    func getDaysRemaining(from date: Date = Date()) -> Int {
        guard let nextDate = nextOccurrence else { return 0 }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: nextDate))
        return max(0, components.day ?? 0)
    }
    
    func getDaysPassed(from date: Date = Date()) -> Int {
        guard nextOccurrence != nil else { return 0 }
        let calendar = Calendar.current
        
        // Calculate days from start of year to now
        let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: date))!
        let components = calendar.dateComponents([.day], from: startOfYear, to: calendar.startOfDay(for: date))
        return components.day ?? 0
    }
    
    func getProgressPercentage(from date: Date = Date()) -> Double {
        let totalDays = getDaysRemaining(from: date) + getDaysPassed(from: date)
        guard totalDays > 0 else { return 0 }
        return Double(getDaysPassed(from: date)) / Double(totalDays)
    }
    
    func getStabilityPercentage() -> Int {
        // Returns a percentage based on days remaining until the holiday
        // 100% when the holiday is today, decreasing as more days pass
        let daysRemaining = getDaysRemaining()
        
        // If holiday is today, return 100%
        if daysRemaining == 0 {
            return 100
        }
        
        // Calculate percentage based on a year-long scale
        // 365 days = 0%, 0 days = 100%
        // Using a curve so it feels more natural
        let percentage = (1.0 - Double(daysRemaining) / 365.0) * 100.0
        return max(0, min(100, Int(percentage)))
    }
}

// MARK: - EventDTO for JSON Import

struct EventDTO: Codable {
    let id: String
    let name: String
    let regions: [String]
    let category: String
    let isDayOff: Bool
    let dateRule: DateRule
    let explanation: String
    let ruleDescription: String
    let stabilityType: String
}

