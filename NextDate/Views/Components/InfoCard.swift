//
//  InfoCard.swift
//  NextDate
//
//  Info card component for event detail screen
//

import SwiftUI

struct InfoCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppColors.cardBackground)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
        )
    }
}

// MARK: - Info Card Variants

struct DateCard: View {
    let date: Date
    
    var body: some View {
        InfoCard {
            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .font(.system(size: 22))
                    .foregroundColor(AppColors.accentRed)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("DATE")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(0.5)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(formatDate(date))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AppColors.primaryText)
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d, yyyy"
        return formatter.string(from: date)
    }
}

struct StabilityCard: View {
    let stabilityType: StabilityType
    
    var body: some View {
        InfoCard {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppColors.stabilityBlueLight)
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "checkmark.shield")
                        .font(.system(size: 20))
                        .foregroundColor(AppColors.stabilityBlue)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("DATE STABILITY")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(0.5)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(stabilityType.displayName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppColors.stabilityBlue)
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct ExplanationCard: View {
    let explanation: String
    let ruleDescription: String
    
    var body: some View {
        InfoCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "info.circle")
                    .font(.system(size: 22))
                    .foregroundColor(AppColors.accentRed)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("WHY THIS DATE MOVES")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(0.5)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(explanation)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(AppColors.primaryText)
                        .lineSpacing(4)
                    
                    // Rule pill
                    Text(ruleDescription)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColors.accentRed)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(AppColors.accentRedLight)
                        )
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct CountdownCard: View {
    let event: Event
    @State private var timer: Timer?
    @State private var timeRemaining: TimeInterval = 0
    
    var body: some View {
        InfoCard {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.accentRed)
                    
                    Text("COUNTDOWN")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(0.5)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Text("\(event.getDaysRemaining()) Days")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(AppColors.accentRed)
                
                Text(formatTimeRemaining())
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(AppColors.accentRed)
                    .monospacedDigit()
                
                Text("remaining until event day")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .onAppear {
                updateTimeRemaining()
                timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                    updateTimeRemaining()
                }
            }
            .onDisappear {
                timer?.invalidate()
            }
        }
    }
    
    private func updateTimeRemaining() {
        guard let nextDate = event.nextOccurrence else { return }
        timeRemaining = nextDate.timeIntervalSince(Date())
    }
    
    private func formatTimeRemaining() -> String {
        guard timeRemaining > 0 else { return "00:00:00" }
        
        let hours = Int(timeRemaining) / 3600
        let minutes = (Int(timeRemaining) % 3600) / 60
        let seconds = Int(timeRemaining) % 60
        
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

struct ForecastRow: View {
    let year: Int
    let date: Date
    
    var body: some View {
        HStack {
            Text(yearString)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(AppColors.accentRed)
            
            Spacer()
            
            Text(formatDate(date))
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(AppColors.primaryText)
        }
        .padding(.vertical, 8)
    }
    
    private var yearString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ""
        return formatter.string(from: NSNumber(value: year)) ?? "\(year)"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: date)
    }
}

struct ForecastCard: View {
    let event: Event
    
    var body: some View {
        InfoCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("5-Year Forecast")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppColors.primaryText)
                
                Text("Future dates for planning")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.secondaryText)
                
                VStack(spacing: 0) {
                    ForEach(event.getForecast(), id: \.year) { forecast in
                        ForecastRow(year: forecast.year, date: forecast.date)
                        
                        if forecast.year != event.getForecast().last?.year {
                            Divider()
                                .background(AppColors.cardBorder)
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
    }
}

struct AboutCard: View {
    let aboutText: String
    let eventType: String
    let regions: String
    
    var body: some View {
        InfoCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("ABOUT")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(0.5)
                    .foregroundColor(AppColors.secondaryText)
                
                Text(aboutText)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(AppColors.primaryText)
                    .lineSpacing(4)
                
                Divider()
                    .background(AppColors.cardBorder)
                
                InfoRow(label: "Event Type:", value: eventType)
                InfoRow(label: "Regions:", value: regions)
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(AppColors.secondaryText)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppColors.primaryText)
        }
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            DateCard(date: Date())
            StabilityCard(stabilityType: .ruleBased)
            ExplanationCard(
                explanation: "Memorial Day is observed on the last Monday in May, ensuring a three-day weekend.",
                ruleDescription: "Last Monday in May"
            )
        }
        .padding()
    }
    .background(AppColors.background)
}
