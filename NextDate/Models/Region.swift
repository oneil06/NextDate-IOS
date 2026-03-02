//
//  Region.swift
//  NextDate
//
//  Region model for supported countries
//

import Foundation

enum Region: String, CaseIterable, Identifiable, Codable {
    case jamaica = "JM"
    case unitedStates = "US"
    case unitedKingdom = "GB"
    case canada = "CA"
    case australia = "AU"
    
    var id: String { rawValue }
    
    var name: String {
        switch self {
        case .jamaica:
            return "Jamaica"
        case .unitedStates:
            return "United States"
        case .unitedKingdom:
            return "United Kingdom"
        case .canada:
            return "Canada"
        case .australia:
            return "Australia"
        }
    }
    
    var flag: String {
        switch self {
        case .jamaica:
            return "🇯🇲"
        case .unitedStates:
            return "🇺🇸"
        case .unitedKingdom:
            return "🇬🇧"
        case .canada:
            return "🇨🇦"
        case .australia:
            return "🇦🇺"
        }
    }
    
    var displayName: String {
        return "\(flag) \(name)"
    }
}
