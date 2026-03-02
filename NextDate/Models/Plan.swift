//
//  Plan.swift
//  NextDate
//
//  Smart Holiday Planning model
//

import SwiftUI
import SwiftData

@Model
class Plan {
    @Attribute(.unique) var id: String
    var name: String
    var eventId: String? // Reference to event if planning around one
    var startDate: Date
    var endDate: Date
    var notes: String?
    var includeWeekends: Bool
    var createdAt: Date
    
    // Vacation days selected (as individual dates)
    var vacationDayTimestamps: [Date]
    
    init(
        id: String = UUID().uuidString,
        name: String,
        eventId: String? = nil,
        startDate: Date,
        endDate: Date,
        notes: String? = nil,
        includeWeekends: Bool = true,
        vacationDays: [Date] = []
    ) {
        self.id = id
        self.name = name
        self.eventId = eventId
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.includeWeekends = includeWeekends
        self.vacationDayTimestamps = vacationDays
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    var vacationDays: [Date] {
        vacationDayTimestamps
    }
    
    var totalBreakDays: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: endDate))
        return (components.day ?? 0) + 1 // Include both start and end
    }
    
    var vacationDaysCount: Int {
        return vacationDayTimestamps.count
    }
    
    var holidayDays: Int {
        // Days that are holidays (not vacation days)
        return totalBreakDays - vacationDaysCount
    }
    
    // MARK: - Breakdown
    
    func getBreakdown() -> [PlanDay] {
        let calendar = Calendar.current
        var days: [PlanDay] = []
        
        var currentDate = startDate
        while currentDate <= endDate {
            let isVacation = vacationDayTimestamps.contains { calendar.isDate($0, inSameDayAs: currentDate) }
            let weekday = calendar.component(.weekday, from: currentDate)
            let isWeekend = weekday == 1 || weekday == 7
            
            let type: PlanDayType
            if isVacation {
                type = .vacation
            } else if isWeekend {
                type = .weekend
            } else {
                type = .holiday
            }
            
            days.append(PlanDay(date: currentDate, type: type))
            
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }
        
        return days
    }
    
    // MARK: - Share Text
    
    func generateShareText(eventName: String? = nil) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        
        var text = "🗓️ \(name)\n"
        text += "📅 \(formatter.string(from: startDate)) - \(formatter.string(from: endDate))\n"
        text += "✈️ Vacation Days Used: \(vacationDaysCount)\n"
        text += "🌴 Total Break: \(totalBreakDays) days\n"
        
        if let notes = notes, !notes.isEmpty {
            text += "📝 \(notes)\n"
        }
        
        text += "\nPlanned with NextDate 📱"
        
        return text
    }
}

// MARK: - Plan Day

struct PlanDay: Identifiable {
    let id = UUID()
    let date: Date
    let type: PlanDayType
}

enum PlanDayType {
    case holiday
    case vacation
    case weekend
    
    var displayName: String {
        switch self {
        case .holiday:
            return "Holiday"
        case .vacation:
            return "Vacation Day"
        case .weekend:
            return "Weekend"
        }
    }
    
    var color: Color {
        switch self {
        case .holiday:
            return AppColors.accentRed
        case .vacation:
            return AppColors.dayOffGreen
        case .weekend:
            return AppColors.secondaryText
        }
    }
}

// MARK: - Vacation Suggestion

struct VacationSuggestion: Identifiable {
    let id = UUID()
    let vacationDaysNeeded: Int
    let totalBreakDays: Int
    let pattern: String
    let recommendedDates: [Date]
}
