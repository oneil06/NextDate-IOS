//
//  EventCategory.swift
//  NextDate
//
//  Event category types
//

import Foundation

enum EventCategory: String, Codable, CaseIterable {
    case publicHoliday = "Public Holiday"
    case religious = "Religious"
    case observance = "Observance"
    case cultural = "Cultural"
    case season = "Season"
    
    var displayName: String {
        return rawValue
    }
}

enum StabilityType: String, Codable {
    case fixed = "Fixed"
    case ruleBased = "Rule-Based"
    case lunarBased = "Lunar-Based"
    case seasonal = "Seasonal"
    
    var displayName: String {
        return rawValue
    }
    
    var color: String {
        switch self {
        case .fixed:
            return "#78CB79" // Green
        case .ruleBased:
            return "#4A90D9" // Blue
        case .lunarBased:
            return "#CA5B59" // Red
        case .seasonal:
            return "#F5A623" // Orange
        }
    }
}
