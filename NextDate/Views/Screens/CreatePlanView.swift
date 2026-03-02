//
//  CreatePlanView.swift
//  NextDate
//
//  Create holiday plan sheet
//

import SwiftUI

struct CreatePlanView: View {
    let eventId: String
    let eventName: String
    let eventDate: Date
    
    @Environment(\.dismiss) private var dismiss
    @State private var dataStore = DataStore.shared
    
    @State private var planName: String
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var notes: String = ""
    @State private var includeWeekends: Bool = true
    @State private var selectedVacationDays: Set<Date> = []
    @State private var suggestions: [VacationSuggestion] = []
    @State private var viewOffset: CGFloat = 50
    @State private var viewOpacity: Double = 0
    
    private let calendar = Calendar.current
    
    init(eventId: String, eventName: String, eventDate: Date) {
        self.eventId = eventId
        self.eventName = eventName
        self.eventDate = eventDate
        
        // Default plan name and dates
        _planName = State(initialValue: "\(eventName) Break")
        _startDate = State(initialValue: Calendar.current.date(byAdding: .day, value: -1, to: eventDate) ?? eventDate)
        _endDate = State(initialValue: Calendar.current.date(byAdding: .day, value: 1, to: eventDate) ?? eventDate)
    }
    
    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Create Plan")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        Text("Plan around \(eventName)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .slideInFromBottom(delay: 0.1)
                    
                    // Plan Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Plan Name")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Enter plan name", text: $planName)
                            .font(.system(size: 16))
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                            )
                    }
                    .padding(.horizontal, 20)
                    .slideInFromBottom(delay: 0.2)
                    
                    // Date Range
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Date Range")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.secondaryText)
                        
                        HStack(spacing: 12) {
                            DatePicker("Start", selection: $startDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white)
                                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                                )
                            
                            DatePicker("End", selection: $endDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white)
                                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Include Weekends Toggle
                    Toggle(isOn: $includeWeekends) {
                        Text("Include weekends automatically")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.primaryText)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                    )
                    .padding(.horizontal, 20)
                    
                    // Suggestions Section
                    if !suggestions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Smart Suggestions")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(AppColors.primaryText)
                            
                            Text("Maximize your break with these options")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppColors.secondaryText)
                            
                            ForEach(suggestions) { suggestion in
                                SuggestionCard(suggestion: suggestion) {
                                    applySuggestion(suggestion)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    }
                    
                    // Vacation Days Picker
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Add Vacation Days")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        Text("Tap dates to select vacation days")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        VacationDaysGrid(
                            startDate: startDate,
                            endDate: endDate,
                            eventDate: eventDate,
                            selectedDays: $selectedVacationDays
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                    // Summary
                    PlanSummaryCard(
                        vacationDays: selectedVacationDays.count,
                        totalBreak: calculateTotalBreak()
                    )
                    .padding(.horizontal, 20)
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes (Optional)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextEditor(text: $notes)
                            .font(.system(size: 16))
                            .frame(height: 100)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    // Save Button
                    Button(action: savePlan) {
                        Text("Save Plan")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppColors.accentRed)
                                    .shadow(color: AppColors.accentRed.opacity(0.4), radius: 12, x: 0, y: 4)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
        }
        .offset(y: viewOffset)
        .opacity(viewOpacity)
        .onAppear {
            withAnimation(AppAnimations.easeOut) {
                viewOffset = 0
                viewOpacity = 1
            }
            suggestions = PlannerEngine.shared.generateSuggestions(for: eventDate, includeWeekends: includeWeekends)
        }
    }
    
    private func calculateTotalBreak() -> Int {
        let components = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: endDate))
        return (components.day ?? 0) + 1
    }
    
    private func applySuggestion(_ suggestion: VacationSuggestion) {
        selectedVacationDays = Set(suggestion.recommendedDates)
        
        // Recalculate date range
        let allDates = [eventDate] + suggestion.recommendedDates
        if let minDate = allDates.min(), let maxDate = allDates.max() {
            startDate = minDate
            endDate = maxDate
        }
    }
    
    private func savePlan() {
        let plan = Plan(
            name: planName,
            eventId: eventId,
            startDate: startDate,
            endDate: endDate,
            notes: notes.isEmpty ? nil : notes,
            includeWeekends: includeWeekends,
            vacationDays: Array(selectedVacationDays)
        )
        
        dataStore.savePlan(plan)
        dismiss()
    }
}

// MARK: - Subviews

struct SuggestionCard: View {
    let suggestion: VacationSuggestion
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.pattern)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColors.primaryText)
                    
                    Text("\(suggestion.vacationDaysNeeded) vacation day\(suggestion.vacationDaysNeeded == 1 ? "" : "s") → \(suggestion.totalBreakDays)-day break")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(AppColors.accentRed)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct VacationDaysGrid: View {
    let startDate: Date
    let endDate: Date
    let eventDate: Date
    @Binding var selectedDays: Set<Date>
    
    private let calendar = Calendar.current
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
            ForEach(getDatesInRange(), id: \.self) { date in
                DayCell(
                    date: date,
                    isEventDate: calendar.isDate(date, inSameDayAs: eventDate),
                    isSelected: selectedDays.contains(date),
                    isWeekend: isWeekend(date)
                ) {
                    toggleDate(date)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
        )
    }
    
    private func getDatesInRange() -> [Date] {
        var dates: [Date] = []
        var currentDate = startDate
        
        while currentDate <= endDate {
            dates.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }
        
        return dates
    }
    
    private func isWeekend(_ date: Date) -> Bool {
        let weekday = calendar.component(.weekday, from: date)
        return weekday == 1 || weekday == 7
    }
    
    private func toggleDate(_ date: Date) {
        if selectedDays.contains(date) {
            selectedDays.remove(date)
        } else {
            selectedDays.insert(date)
        }
    }
}

struct DayCell: View {
    let date: Date
    let isEventDate: Bool
    let isSelected: Bool
    let isWeekend: Bool
    let action: () -> Void
    
    private let calendar = Calendar.current
    
    var body: some View {
        Button(action: action) {
            Text("\(calendar.component(.day, from: date))")
                .font(.system(size: 14, weight: isEventDate ? .bold : .medium))
                .foregroundColor(foregroundColor)
                .frame(width: 36, height: 36)
                .background(backgroundColor)
                .clipShape(Circle())
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var foregroundColor: Color {
        if isEventDate {
            return .white
        } else if isSelected {
            return .white
        } else if isWeekend {
            return AppColors.secondaryText
        } else {
            return AppColors.primaryText
        }
    }
    
    private var backgroundColor: Color {
        if isEventDate {
            return AppColors.accentRed
        } else if isSelected {
            return AppColors.dayOffGreen
        } else if isWeekend {
            return AppColors.progressTrack
        } else {
            return Color.clear
        }
    }
}

struct PlanSummaryCard: View {
    let vacationDays: Int
    let totalBreak: Int
    
    var body: some View {
        HStack(spacing: 16) {
            SummaryItem(
                value: "\(vacationDays)",
                label: "Vacation Days",
                color: AppColors.dayOffGreen
            )
            
            Divider()
                .frame(height: 40)
            
            SummaryItem(
                value: "\(totalBreak)",
                label: "Total Break",
                color: AppColors.accentRed
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
        )
    }
}

struct SummaryItem: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    CreatePlanView(
        eventId: "test",
        eventName: "Memorial Day",
        eventDate: Date()
    )
}
