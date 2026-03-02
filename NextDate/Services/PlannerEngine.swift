//
//  PlannerEngine.swift
//  NextDate
//
//  Smart Holiday Planning calculations and suggestions
//

import Foundation

class PlannerEngine {
    static let shared = PlannerEngine()
    private let calendar = Calendar.current
    
    private init() {}
    
    // MARK: - Suggestions
    
    func generateSuggestions(for eventDate: Date, includeWeekends: Bool = true) -> [VacationSuggestion] {
        let suggestions: [VacationSuggestion] = [
            generateSuggestion(for: eventDate, vacationDays: 1, includeWeekends: includeWeekends),
            generateSuggestion(for: eventDate, vacationDays: 2, includeWeekends: includeWeekends),
            generateSuggestion(for: eventDate, vacationDays: 3, includeWeekends: includeWeekends)
        ].compactMap { $0 }
        
        return suggestions
    }
    
    private func generateSuggestion(for eventDate: Date, vacationDays: Int, includeWeekends: Bool) -> VacationSuggestion? {
        let weekday = calendar.component(.weekday, from: eventDate)
        
        // Determine best vacation pattern based on which day the holiday falls on
        var recommendedDates: [Date] = []
        var pattern = ""
        var totalBreak = 0
        
        switch weekday {
        case 2: // Monday - Holiday is on Monday
            if vacationDays == 1 {
                // Take Friday before
                recommendedDates = [calendar.date(byAdding: .day, value: -3, to: eventDate)!]
                pattern = "Take Friday → Get 4-day break"
                totalBreak = 4
            } else if vacationDays == 2 {
                // Take Thursday-Friday
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -4, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -3, to: eventDate)!
                ]
                pattern = "Take Thu-Fri → Get 5-day break"
                totalBreak = 5
            } else {
                // Extended vacation
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -2, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 1, to: eventDate)!
                ]
                pattern = "Extended weekend → Get 6-day break"
                totalBreak = 6
            }
            
        case 3: // Tuesday
            if vacationDays == 1 {
                recommendedDates = [calendar.date(byAdding: .day, value: -1, to: eventDate)!]
                pattern = "Take Monday → Get 4-day break"
                totalBreak = 4
            } else if vacationDays == 2 {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -3, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!
                ]
                pattern = "Take Thu,Mon → Get 5-day break"
                totalBreak = 5
            } else {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -4, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -3, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!
                ]
                pattern = "Take Thu-Fri,Mon → Get 6-day break"
                totalBreak = 6
            }
            
        case 4: // Wednesday
            if vacationDays == 1 {
                pattern = "Mid-week holiday → 1-day break"
                totalBreak = 1
            } else if vacationDays == 2 {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 1, to: eventDate)!
                ]
                pattern = "Take Mon,Fri → Get 5-day break"
                totalBreak = 5
            } else {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -2, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 1, to: eventDate)!
                ]
                pattern = "Take Tue-Thu → Get 5-day break"
                totalBreak = 5
            }
            
        case 5: // Thursday
            if vacationDays == 1 {
                recommendedDates = [calendar.date(byAdding: .day, value: 1, to: eventDate)!]
                pattern = "Take Friday → Get 4-day break"
                totalBreak = 4
            } else if vacationDays == 2 {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: 1, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 4, to: eventDate)!
                ]
                pattern = "Take Fri,Mon → Get 5-day break"
                totalBreak = 5
            } else {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: 1, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 2, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 4, to: eventDate)!
                ]
                pattern = "Take Fri-Sat,Mon → Get 6-day break"
                totalBreak = 6
            }
            
        case 6: // Friday
            if vacationDays == 1 {
                recommendedDates = [calendar.date(byAdding: .day, value: -1, to: eventDate)!]
                pattern = "Take Thursday → Get 4-day break"
                totalBreak = 4
            } else if vacationDays == 2 {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -2, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!
                ]
                pattern = "Take Wed-Thu → Get 5-day break"
                totalBreak = 5
            } else {
                recommendedDates = [
                    calendar.date(byAdding: .day, value: -2, to: eventDate)!,
                    calendar.date(byAdding: .day, value: -1, to: eventDate)!,
                    calendar.date(byAdding: .day, value: 1, to: eventDate)!
                ]
                pattern = "Extended weekend → Get 6-day break"
                totalBreak = 6
            }
            
        case 7: // Saturday
            if vacationDays >= 1 {
                recommendedDates = [calendar.date(byAdding: .day, value: -1, to: eventDate)!]
                pattern = "Take Friday → Get 3-day break"
                totalBreak = 3
            }
            
        case 1: // Sunday
            if vacationDays >= 1 {
                recommendedDates = [calendar.date(byAdding: .day, value: 1, to: eventDate)!]
                pattern = "Take Monday → Get 3-day break"
                totalBreak = 3
            }
            
        default:
            return nil
        }
        
        return VacationSuggestion(
            vacationDaysNeeded: vacationDays,
            totalBreakDays: totalBreak,
            pattern: pattern,
            recommendedDates: recommendedDates
        )
    }
    
    // MARK: - Date Range Calculation
    
    func calculateOptimalRange(eventDate: Date, vacationDays: [Date]) -> (start: Date, end: Date) {
        let allDates = [eventDate] + vacationDays
        
        guard let minDate = allDates.min(),
              let maxDate = allDates.max() else {
            return (eventDate, eventDate)
        }
        
        // Include surrounding weekends if they exist
        let startWeekday = calendar.component(.weekday, from: minDate)
        let endWeekday = calendar.component(.weekday, from: maxDate)
        
        var start = minDate
        var end = maxDate
        
        // If start is not Saturday, include previous weekend if close
        if startWeekday != 7 { // Not Saturday
            if let previousSaturday = calendar.date(byAdding: .day, value: -(startWeekday + 6) % 7, to: minDate) {
                let daysDiff = calendar.dateComponents([.day], from: previousSaturday, to: minDate).day ?? 0
                if daysDiff <= 2 {
                    start = previousSaturday
                }
            }
        }
        
        // If end is not Sunday, include next weekend if close
        if endWeekday != 1 { // Not Sunday
            if let nextSunday = calendar.date(byAdding: .day, value: (8 - endWeekday) % 7, to: maxDate) {
                let daysDiff = calendar.dateComponents([.day], from: maxDate, to: nextSunday).day ?? 0
                if daysDiff <= 2 {
                    end = nextSunday
                }
            }
        }
        
        return (start, end)
    }
}
