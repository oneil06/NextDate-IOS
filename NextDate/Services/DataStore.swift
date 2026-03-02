//
//  DataStore.swift
//  NextDate
//
//  Data management and seeding
//

import Foundation
import SwiftData

@Observable
class DataStore {
    static let shared = DataStore()
    
    private var modelContainer: ModelContainer?
    private var modelContext: ModelContext?
    
    // Notification for when events should be reloaded
    var eventsReloadTrigger: Int = 0
    
    var selectedRegion: Region = .jamaica {
        didSet {
            UserDefaults.standard.set(selectedRegion.rawValue, forKey: "selectedRegion")
            // Trigger event reload when region changes
            eventsReloadTrigger += 1
        }
    }
    
    var showDaysOffOnly: Bool = false {
        didSet {
            UserDefaults.standard.set(showDaysOffOnly, forKey: "showDaysOffOnly")
        }
    }
    
    var launchAnimationTrigger: Int = 0
    
    var hasShownRegionPrompt: Bool = false {
        didSet {
            UserDefaults.standard.set(hasShownRegionPrompt, forKey: "hasShownRegionPrompt")
        }
    }
    
    private init() {
        // Load saved preferences
        if let savedRegion = UserDefaults.standard.string(forKey: "selectedRegion"),
           let region = Region(rawValue: savedRegion) {
            self.selectedRegion = region
        }
        self.showDaysOffOnly = UserDefaults.standard.bool(forKey: "showDaysOffOnly")
        self.hasShownRegionPrompt = UserDefaults.standard.bool(forKey: "hasShownRegionPrompt")
    }
    
    func setupModelContainer(_ container: ModelContainer) {
        self.modelContainer = container
        self.modelContext = ModelContext(container)
        
        // Seed data synchronously to ensure it's ready
        Task {
            await seedDataIfNeeded()
            // Trigger reload after seeding
            await MainActor.run {
                self.eventsReloadTrigger += 1
            }
        }
    }
    
    // MARK: - Data Seeding
    
    @MainActor
    private func seedDataIfNeeded() async {
        guard let context = modelContext else { return }
        
        // Check if we already have events
        let descriptor = FetchDescriptor<Event>()
        if let existingEvents = try? context.fetch(descriptor), !existingEvents.isEmpty {
            // Delete existing events and re-seed to include new events
            for event in existingEvents {
                context.delete(event)
            }
            try? context.save()
        }
        
        // Seed events
        let events = createSeedEvents()
        for event in events {
            context.insert(event)
        }
        
        try? context.save()
    }
    
    private func createSeedEvents() -> [Event] {
        var events: [Event] = []
        
        // MARK: - United States Holidays
        events.append(Event(
            id: "us-memorial-day",
            name: "Memorial Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 5, weekday: 2, nth: -1), // Last Monday in May
            explanation: "Memorial Day is observed on the last Monday in May, ensuring a three-day weekend to honor military personnel who died in service.",
            ruleDescription: "Last Monday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-juneteenth",
            name: "Juneteenth",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 6, day: 19),
            explanation: "Juneteenth commemorates the emancipation of enslaved African Americans. It is celebrated on June 19th.",
            ruleDescription: "June 19 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-independence-day",
            name: "Independence Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 7, day: 4),
            explanation: "Independence Day celebrates the Declaration of Independence of the United States on July 4, 1776.",
            ruleDescription: "July 4 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-labor-day",
            name: "Labor Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 9, weekday: 2, nth: 1), // First Monday in September
            explanation: "Labor Day honors the American labor movement. It falls on the first Monday in September.",
            ruleDescription: "First Monday in September",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-thanksgiving",
            name: "Thanksgiving Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 11, weekday: 5, nth: 4), // Fourth Thursday in November
            explanation: "Thanksgiving is a federal holiday celebrated on the fourth Thursday of November. It originated as a harvest festival.",
            ruleDescription: "Fourth Thursday in November",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-easter",
            name: "Easter Sunday",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .easter(),
            explanation: "Easter Sunday celebrates the resurrection of Jesus Christ. Its date varies based on the ecclesiastical approximation of the March equinox.",
            ruleDescription: "First Sunday after first full moon on or after March 21",
            stabilityType: .ruleBased
        ))
        
        // Additional US events
        events.append(Event(
            id: "us-new-year",
            name: "New Year's Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 1, day: 1),
            explanation: "New Year's Day is celebrated on January 1st, marking the first day of the Gregorian calendar year.",
            ruleDescription: "January 1 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-world-braille",
            name: "World Braille Day",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 4),
            explanation: "World Braille Day is observed on January 4th to raise awareness about the rights of blind and visually impaired people.",
            ruleDescription: "January 4 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-mlk-day",
            name: "Martin Luther King Jr. Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 1, weekday: 2, nth: 3), // Third Monday in January
            explanation: "Martin Luther King Jr. Day honors the civil rights leader and is observed on the third Monday in January.",
            ruleDescription: "Third Monday in January",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-valentines",
            name: "Valentine's Day",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 2, day: 14),
            explanation: "Valentine's Day is celebrated on February 14th as a romantic celebration of love and affection.",
            ruleDescription: "February 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-presidents-day",
            name: "Presidents' Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 2, weekday: 2, nth: 3), // Third Monday in February
            explanation: "Presidents' Day honors all U.S. presidents and is observed on the third Monday in February.",
            ruleDescription: "Third Monday in February",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-st-patricks",
            name: "St. Patrick's Day",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 3, day: 17),
            explanation: "St. Patrick's Day celebrates Irish culture and is observed on March 17th.",
            ruleDescription: "March 17 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-mothers-day",
            name: "Mother's Day",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 5, weekday: 1, nth: 2), // Second Sunday in May
            explanation: "Mother's Day is celebrated on the second Sunday in May to honor mothers and maternal bonds.",
            ruleDescription: "Second Sunday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-flag-day",
            name: "Flag Day",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 6, day: 14),
            explanation: "Flag Day commemorates the adoption of the flag of the United States on June 14, 1777.",
            ruleDescription: "June 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-fathers-day",
            name: "Father's Day",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 6, weekday: 1, nth: 3), // Third Sunday in June
            explanation: "Father's Day is celebrated on the third Sunday in June to honor fathers and paternal bonds.",
            ruleDescription: "Third Sunday in June",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-columbus-day",
            name: "Columbus Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 10, weekday: 2, nth: 2), // Second Monday in October
            explanation: "Columbus Day commemorates the arrival of Christopher Columbus in the Americas in 1492.",
            ruleDescription: "Second Monday in October",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "us-halloween",
            name: "Halloween",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 10, day: 31),
            explanation: "Halloween is celebrated on October 31st with costumes, trick-or-treating, and spooky festivities.",
            ruleDescription: "October 31 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-veterans-day",
            name: "Veterans Day",
            regions: [.unitedStates],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 11, day: 11),
            explanation: "Veterans Day honors military veterans of the United States Armed Forces.",
            ruleDescription: "November 11 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-christmas-eve",
            name: "Christmas Eve",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 24),
            explanation: "Christmas Eve is celebrated on December 24th as the day before Christmas Day.",
            ruleDescription: "December 24 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "us-new-years-eve",
            name: "New Year's Eve",
            regions: [.unitedStates],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 31),
            explanation: "New Year's Eve is celebrated on December 31st, the last day of the Gregorian calendar year.",
            ruleDescription: "December 31 annually",
            stabilityType: .fixed
        ))
        
        // MARK: - Jamaica Holidays
        events.append(Event(
            id: "jm-new-year",
            name: "New Year's Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 1, day: 1),
            explanation: "New Year's Day is celebrated on January 1st, marking the first day of the Gregorian calendar year.",
            ruleDescription: "January 1 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-good-friday",
            name: "Good Friday",
            regions: [.jamaica],
            category: .religious,
            isDayOff: true,
            dateRule: .easterMinus(days: 2), // 2 days before Easter
            explanation: "Good Friday commemorates the crucifixion of Jesus Christ. It is observed as a national holiday in Jamaica.",
            ruleDescription: "2 days before Easter Sunday",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-easter-monday",
            name: "Easter Monday",
            regions: [.jamaica],
            category: .religious,
            isDayOff: true,
            dateRule: .easterPlus(days: 1), // 1 day after Easter
            explanation: "Easter Monday is the day after Easter Sunday. It is observed as a national holiday in Jamaica.",
            ruleDescription: "1 day after Easter Sunday",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-ash-wednesday",
            name: "Ash Wednesday",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .easterMinus(days: 46), // 46 days before Easter
            explanation: "Ash Wednesday marks the beginning of Lent in the Christian calendar. It occurs 46 days before Easter. In Jamaica, it is observed as a public holiday.",
            ruleDescription: "46 days before Easter Sunday",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-independence",
            name: "Independence Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 8, day: 6),
            explanation: "Jamaica Independence Day commemorates Jamaica's independence from the United Kingdom on August 6, 1962.",
            ruleDescription: "August 6 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-heroes-day",
            name: "National Heroes Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 10, weekday: 2, nth: 3), // Third Monday in October
            explanation: "National Heroes Day honors Jamaica's seven national heroes. It is celebrated on the third Monday in October.",
            ruleDescription: "Third Monday in October",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-emancipation",
            name: "Emancipation Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 8, day: 1),
            explanation: "Emancipation Day marks the abolition of slavery in Jamaica on August 1, 1834.",
            ruleDescription: "August 1 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-labour-day",
            name: "Labour Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 5, day: 23),
            explanation: "Labour Day in Jamaica commemorates the 1938 labour rebellion. It is celebrated on May 23rd.",
            ruleDescription: "May 23 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-christmas",
            name: "Christmas Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 12, day: 25),
            explanation: "Christmas Day celebrates the birth of Jesus Christ. It is observed on December 25th.",
            ruleDescription: "December 25 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-boxing-day",
            name: "Boxing Day",
            regions: [.jamaica],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 12, day: 26),
            explanation: "Boxing Day is celebrated the day after Christmas. It originated as a day to give gifts to the poor.",
            ruleDescription: "December 26 annually",
            stabilityType: .fixed
        ))
        
        // Additional Jamaican events
        events.append(Event(
            id: "jm-valentines",
            name: "Valentine's Day",
            regions: [.jamaica],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 2, day: 14),
            explanation: "Valentine's Day is celebrated on February 14th as a romantic celebration of love and affection.",
            ruleDescription: "February 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-march-equinox",
            name: "March Equinox",
            regions: [.jamaica],
            category: .season,
            isDayOff: false,
            dateRule: .fixed(month: 3, day: 20),
            explanation: "The March equinox marks the start of spring in the Northern Hemisphere when day and night are of equal duration.",
            ruleDescription: "March 20 annually",
            stabilityType: .seasonal
        ))
        
        events.append(Event(
            id: "jm-easter-sunday",
            name: "Easter Sunday",
            regions: [.jamaica],
            category: .observance,
            isDayOff: false,
            dateRule: .easter(),
            explanation: "Easter Sunday celebrates the resurrection of Jesus Christ. Its date varies based on the ecclesiastical approximation of the March equinox.",
            ruleDescription: "First Sunday after first full moon on or after March 21",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-mothers-day",
            name: "Mother's Day",
            regions: [.jamaica],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 5, weekday: 1, nth: 2), // Second Sunday in May
            explanation: "Mother's Day is celebrated on the second Sunday in May to honor mothers and maternal bonds.",
            ruleDescription: "Second Sunday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-fathers-day",
            name: "Father's Day",
            regions: [.jamaica],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 6, weekday: 1, nth: 3), // Third Sunday in June
            explanation: "Father's Day is celebrated on the third Sunday in June to honor fathers and paternal bonds.",
            ruleDescription: "Third Sunday in June",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "jm-june-solstice",
            name: "June Solstice",
            regions: [.jamaica],
            category: .season,
            isDayOff: false,
            dateRule: .fixed(month: 6, day: 21),
            explanation: "The June solstice marks the start of summer in the Northern Hemisphere, the day with the longest daylight.",
            ruleDescription: "June 21 annually",
            stabilityType: .seasonal
        ))
        
        events.append(Event(
            id: "jm-september-equinox",
            name: "September Equinox",
            regions: [.jamaica],
            category: .season,
            isDayOff: false,
            dateRule: .fixed(month: 9, day: 22),
            explanation: "The September equinox marks the start of autumn in the Northern Hemisphere when day and night are of equal duration.",
            ruleDescription: "September 22 annually",
            stabilityType: .seasonal
        ))
        
        events.append(Event(
            id: "jm-december-solstice",
            name: "December Solstice",
            regions: [.jamaica],
            category: .season,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 21),
            explanation: "The December solstice marks the start of winter in the Northern Hemisphere, the day with the shortest daylight.",
            ruleDescription: "December 21 annually",
            stabilityType: .seasonal
        ))
        
        events.append(Event(
            id: "jm-christmas-eve",
            name: "Christmas Eve",
            regions: [.jamaica],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 24),
            explanation: "Christmas Eve is celebrated on December 24th as the day before Christmas Day.",
            ruleDescription: "December 24 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "jm-new-years-eve",
            name: "New Year's Eve",
            regions: [.jamaica],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 31),
            explanation: "New Year's Eve is celebrated on December 31st, the last day of the Gregorian calendar year.",
            ruleDescription: "December 31 annually",
            stabilityType: .fixed
        ))
        
        // MARK: - Religious Observances
        events.append(Event(
            id: "eid-al-fitr",
            name: "Eid al-Fitr",
            regions: [.jamaica, .unitedStates, .unitedKingdom, .canada],
            category: .religious,
            isDayOff: false,
            dateRule: .lunarApproximation(month: 4, day: 10), // Approximate
            explanation: "Eid al-Fitr marks the end of Ramadan, the Islamic holy month of fasting. The date follows the Islamic lunar calendar.",
            ruleDescription: "1 Shawwal (Islamic calendar)",
            stabilityType: .lunarBased
        ))
        
        events.append(Event(
            id: "palm-sunday",
            name: "Palm Sunday",
            regions: [.unitedStates, .jamaica, .unitedKingdom, .canada, .australia],
            category: .religious,
            isDayOff: false,
            dateRule: .easter(), // Will calculate based on Easter
            explanation: "Palm Sunday commemorates Jesus' triumphal entry into Jerusalem. It falls on the Sunday before Easter.",
            ruleDescription: "Sunday before Easter",
            stabilityType: .ruleBased
        ))
        
        // MARK: - UK Holidays
        events.append(Event(
            id: "gb-bank-holiday-may",
            name: "Early May Bank Holiday",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 5, weekday: 2, nth: 1), // First Monday in May
            explanation: "The Early May Bank Holiday marks the beginning of spring. It falls on the first Monday in May.",
            ruleDescription: "First Monday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-christmas",
            name: "Christmas Day",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 12, day: 25),
            explanation: "Christmas Day celebrates the birth of Jesus Christ. It is observed on December 25th.",
            ruleDescription: "December 25 annually",
            stabilityType: .fixed
        ))
        
        // Additional UK events
        events.append(Event(
            id: "gb-new-year",
            name: "New Year's Day",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 1, day: 1),
            explanation: "New Year's Day is celebrated on January 1st in the United Kingdom.",
            ruleDescription: "January 1 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-twelfth-night",
            name: "Twelfth Night",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 5),
            explanation: "Twelfth Night is a Christian holiday celebrating the visit of the Magi to the infant Jesus.",
            ruleDescription: "January 5 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-epiphany",
            name: "Epiphany",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 6),
            explanation: "Epiphany is a Christian feast day that celebrates the manifestation of Jesus Christ to the Gentiles.",
            ruleDescription: "January 6 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-orthodox-christmas",
            name: "Orthodox Christmas Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 7),
            explanation: "Orthodox Christmas Day is celebrated by Orthodox Christians in the UK.",
            ruleDescription: "January 7 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-orthodox-new-year",
            name: "Orthodox New Year",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 14),
            explanation: "Orthodox New Year is celebrated by Orthodox Christians following the Julian calendar.",
            ruleDescription: "January 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-valentines",
            name: "Valentine's Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 2, day: 14),
            explanation: "Valentine's Day is celebrated on February 14th as a romantic celebration of love and affection.",
            ruleDescription: "February 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-pancake-day",
            name: "Shrove Tuesday / Pancake Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .easterMinus(days: 47), // 47 days before Easter
            explanation: "Shrove Tuesday, also known as Pancake Day, is a day of confession and repentance before Lent.",
            ruleDescription: "47 days before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-ash-wednesday",
            name: "Ash Wednesday",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .easterMinus(days: 46), // 46 days before Easter
            explanation: "Ash Wednesday marks the beginning of Lent in the Christian calendar.",
            ruleDescription: "46 days before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-st-patricks",
            name: "St. Patrick's Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 3, day: 17),
            explanation: "St. Patrick's Day celebrates Irish culture and is observed on March 17th.",
            ruleDescription: "March 17 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-good-friday",
            name: "Good Friday",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .easterMinus(days: 2), // 2 days before Easter
            explanation: "Good Friday commemorates the crucifixion of Jesus Christ.",
            ruleDescription: "2 days before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-holy-saturday",
            name: "Holy Saturday",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .easterMinus(days: 1), // 1 day before Easter
            explanation: "Holy Saturday is the day before Easter Sunday.",
            ruleDescription: "1 day before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-easter-sunday",
            name: "Easter Sunday",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .easter(),
            explanation: "Easter Sunday celebrates the resurrection of Jesus Christ.",
            ruleDescription: "Variable (first Sunday after first full moon after March 21)",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-easter-monday",
            name: "Easter Monday",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .easterPlus(days: 1), // 1 day after Easter
            explanation: "Easter Monday is the day after Easter Sunday.",
            ruleDescription: "1 day after Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-shakespeare",
            name: "Shakespeare Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 4, day: 23),
            explanation: "Shakespeare Day celebrates the birth and death of William Shakespeare.",
            ruleDescription: "April 23 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-ascension-day",
            name: "Ascension Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .easterPlus(days: 39), // 39 days after Easter
            explanation: "Ascension Day commemorates the ascension of Jesus into heaven.",
            ruleDescription: "39 days after Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-spring-bank",
            name: "Spring Bank Holiday",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 5, weekday: 2, nth: -1), // Last Monday in May
            explanation: "The Spring Bank Holiday is a national holiday in the UK, usually observed on the last Monday in May.",
            ruleDescription: "Last Monday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-kings-birthday",
            name: "King's Birthday",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 6, weekday: 7, nth: 2), // Second Saturday in June
            explanation: "The King's Birthday is celebrated on the second Saturday in June.",
            ruleDescription: "Second Saturday in June",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-fathers-day",
            name: "Father's Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 6, weekday: 1, nth: 3), // Third Sunday in June
            explanation: "Father's Day is celebrated on the third Sunday in June to honor fathers.",
            ruleDescription: "Third Sunday in June",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-june-solstice",
            name: "June Solstice",
            regions: [.unitedKingdom],
            category: .season,
            isDayOff: false,
            dateRule: .fixed(month: 6, day: 21),
            explanation: "The June solstice marks the start of summer in the Northern Hemisphere.",
            ruleDescription: "June 21 annually",
            stabilityType: .seasonal
        ))
        
        events.append(Event(
            id: "gb-windrush-day",
            name: "Windrush Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 6, day: 22),
            explanation: "Windrush Day commemorates the arrival of the Windrush generation in the UK.",
            ruleDescription: "June 22 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-summer-bank",
            name: "Summer Bank Holiday",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 8, weekday: 2, nth: -1), // Last Monday in August
            explanation: "The Summer Bank Holiday is a national holiday in the UK, usually observed on the last Monday in August.",
            ruleDescription: "Last Monday in August",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-halloween",
            name: "Halloween",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 10, day: 31),
            explanation: "Halloween is celebrated on October 31st with costumes and spooky festivities.",
            ruleDescription: "October 31 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-guy-fawkes",
            name: "Guy Fawkes Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 11, day: 5),
            explanation: "Guy Fawkes Day commemorates the failure of the Gunpowder Plot in 1605.",
            ruleDescription: "November 5 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-remembrance",
            name: "Remembrance Sunday",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 11, weekday: 1, nth: 2), // Second Sunday in November
            explanation: "Remembrance Sunday commemorates British servicemen and women who died in wars.",
            ruleDescription: "Second Sunday in November",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "gb-christmas-eve",
            name: "Christmas Eve",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 24),
            explanation: "Christmas Eve is celebrated on December 24th as the day before Christmas.",
            ruleDescription: "December 24 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-boxing-day",
            name: "Boxing Day",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 26),
            explanation: "Boxing Day is celebrated the day after Christmas.",
            ruleDescription: "December 26 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-boxing-substitute",
            name: "Boxing Day (Substitute Day)",
            regions: [.unitedKingdom],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 12, day: 28),
            explanation: "When Boxing Day falls on a weekend, it is observed on the next Monday.",
            ruleDescription: "December 28 (when Dec 26 is weekend)",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "gb-new-years-eve",
            name: "New Year's Eve",
            regions: [.unitedKingdom],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 31),
            explanation: "New Year's Eve is celebrated on December 31st.",
            ruleDescription: "December 31 annually",
            stabilityType: .fixed
        ))
        
        // MARK: - Canada Holidays
        events.append(Event(
            id: "ca-canada-day",
            name: "Canada Day",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 7, day: 1),
            explanation: "Canada Day commemorates the confederation of Canada on July 1, 1867.",
            ruleDescription: "July 1 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-thanksgiving",
            name: "Thanksgiving",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 10, weekday: 2, nth: 2), // Second Monday in October
            explanation: "Canadian Thanksgiving is celebrated on the second Monday in October.",
            ruleDescription: "Second Monday in October",
            stabilityType: .ruleBased
        ))
        
        // Additional Canada events
        events.append(Event(
            id: "ca-new-year",
            name: "New Year's Day",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 1, day: 1),
            explanation: "New Year's Day is celebrated on January 1st in Canada.",
            ruleDescription: "January 1 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-epiphany",
            name: "Epiphany",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 6),
            explanation: "Epiphany is a Christian feast day celebrated in Canada.",
            ruleDescription: "January 6 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-orthodox-christmas",
            name: "Orthodox Christmas Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 7),
            explanation: "Orthodox Christmas Day is celebrated by Orthodox Christians in Canada.",
            ruleDescription: "January 7 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-orthodox-new-year",
            name: "Orthodox New Year",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 1, day: 14),
            explanation: "Orthodox New Year is celebrated by Orthodox Christians in Canada.",
            ruleDescription: "January 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-groundhog",
            name: "Groundhog Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 2, day: 2),
            explanation: "Groundhog Day is celebrated on February 2nd in Canada.",
            ruleDescription: "February 2 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-valentines",
            name: "Valentine's Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 2, day: 14),
            explanation: "Valentine's Day is celebrated on February 14th in Canada.",
            ruleDescription: "February 14 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-flag-day",
            name: "National Flag of Canada Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 2, day: 15),
            explanation: "National Flag of Canada Day celebrates the adoption of the Canadian flag.",
            ruleDescription: "February 15 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-pancake-day",
            name: "Shrove Tuesday / Pancake Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .easterMinus(days: 47), // 47 days before Easter
            explanation: "Shrove Tuesday, also known as Pancake Day, is celebrated in Canada.",
            ruleDescription: "47 days before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-ash-wednesday",
            name: "Ash Wednesday",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .easterMinus(days: 46), // 46 days before Easter
            explanation: "Ash Wednesday marks the beginning of Lent in Canada.",
            ruleDescription: "46 days before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-good-friday",
            name: "Good Friday",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .easterMinus(days: 2), // 2 days before Easter
            explanation: "Good Friday commemorates the crucifixion of Jesus Christ in Canada.",
            ruleDescription: "2 days before Easter",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-easter-sunday",
            name: "Easter Sunday",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .easter(),
            explanation: "Easter Sunday celebrates the resurrection of Jesus Christ in Canada.",
            ruleDescription: "Variable (first Sunday after first full moon after March 21)",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-mothers-day",
            name: "Mother's Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 5, weekday: 1, nth: 2), // Second Sunday in May
            explanation: "Mother's Day is celebrated on the second Sunday in May in Canada.",
            ruleDescription: "Second Sunday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-victoria-day",
            name: "Victoria Day",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 5, weekday: 2, nth: -1), // Last Monday in May
            explanation: "Victoria Day celebrates the birthday of Queen Victoria and marks the unofficial start of summer in Canada.",
            ruleDescription: "Last Monday in May",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-fathers-day",
            name: "Father's Day",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .nthWeekday(month: 6, weekday: 1, nth: 3), // Third Sunday in June
            explanation: "Father's Day is celebrated on the third Sunday in June in Canada.",
            ruleDescription: "Third Sunday in June",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-labour-day",
            name: "Labour Day",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .nthWeekday(month: 9, weekday: 2, nth: 1), // First Monday in September
            explanation: "Labour Day honors workers in Canada and is celebrated on the first Monday in September.",
            ruleDescription: "First Monday in September",
            stabilityType: .ruleBased
        ))
        
        events.append(Event(
            id: "ca-truth-reconciliation",
            name: "National Day for Truth and Reconciliation",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 9, day: 30),
            explanation: "The National Day for Truth and Reconciliation honors the survivors of residential schools in Canada.",
            ruleDescription: "September 30 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-halloween",
            name: "Halloween",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 10, day: 31),
            explanation: "Halloween is celebrated on October 31st in Canada.",
            ruleDescription: "October 31 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-remembrance-day",
            name: "Remembrance Day",
            regions: [.canada],
            category: .publicHoliday,
            isDayOff: false,
            dateRule: .fixed(month: 11, day: 11),
            explanation: "Remembrance Day commemorates Canadians who served in wars and conflicts.",
            ruleDescription: "November 11 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-christmas-eve",
            name: "Christmas Eve",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 24),
            explanation: "Christmas Eve is celebrated on December 24th in Canada.",
            ruleDescription: "December 24 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "ca-new-years-eve",
            name: "New Year's Eve",
            regions: [.canada],
            category: .observance,
            isDayOff: false,
            dateRule: .fixed(month: 12, day: 31),
            explanation: "New Year's Eve is celebrated on December 31st in Canada.",
            ruleDescription: "December 31 annually",
            stabilityType: .fixed
        ))
        
        // MARK: - Australia Holidays
        events.append(Event(
            id: "au-australia-day",
            name: "Australia Day",
            regions: [.australia],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 1, day: 26),
            explanation: "Australia Day commemorates the arrival of the First Fleet at Port Jackson in 1788.",
            ruleDescription: "January 26 annually",
            stabilityType: .fixed
        ))
        
        events.append(Event(
            id: "au-anzac-day",
            name: "Anzac Day",
            regions: [.australia],
            category: .publicHoliday,
            isDayOff: true,
            dateRule: .fixed(month: 4, day: 25),
            explanation: "Anzac Day commemorates the Australian and New Zealand Army Corps who served in WWI. It is observed on April 25th.",
            ruleDescription: "April 25 annually",
            stabilityType: .fixed
        ))
        
        return events
    }
    
    // MARK: - Fetch Methods
    
    func fetchEvents() -> [Event] {
        guard let context = modelContext else { return [] }
        
        let descriptor = FetchDescriptor<Event>(
            sortBy: [SortDescriptor(\.nextOccurrence)]
        )
        
        do {
            let events = try context.fetch(descriptor)
            return filterEvents(events)
        } catch {
            print("Error fetching events: \(error)")
            return []
        }
    }
    
    func fetchPlans() -> [Plan] {
        guard let context = modelContext else { return [] }
        
        let descriptor = FetchDescriptor<Plan>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        do {
            return try context.fetch(descriptor)
        } catch {
            print("Error fetching plans: \(error)")
            return []
        }
    }
    
    func searchEvents(query: String) -> [Event] {
        guard let context = modelContext else { return [] }
        
        // Fetch all and filter in memory since SwiftData predicates are limited
        let descriptor = FetchDescriptor<Event>(
            sortBy: [SortDescriptor(\.nextOccurrence)]
        )
        
        do {
            let events = try context.fetch(descriptor)
            let filtered = events.filter { event in
                event.name.localizedCaseInsensitiveContains(query)
            }
            return filterEvents(filtered)
        } catch {
            print("Error searching events: \(error)")
            return []
        }
    }
    
    private func filterEvents(_ events: [Event]) -> [Event] {
        let regionCode = selectedRegion.rawValue
        return events.filter { event in
            // Filter by region
            let regionMatch = event.regionCodes.contains(regionCode)
            
            // Filter by days off
            let daysOffMatch = !showDaysOffOnly || event.isDayOff
            
            return regionMatch && daysOffMatch
        }
    }
    
    // MARK: - Plan Management
    
    func savePlan(_ plan: Plan) {
        guard let context = modelContext else { return }
        context.insert(plan)
        try? context.save()
    }
    
    func deletePlan(_ plan: Plan) {
        guard let context = modelContext else { return }
        context.delete(plan)
        try? context.save()
    }
    
    // MARK: - Notification Toggle
    
    func toggleNotification(for event: Event) {
        event.notificationEnabled.toggle()
        try? modelContext?.save()
    }
}
