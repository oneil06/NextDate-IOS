//
//  EventCard.swift
//  NextDate
//
//  Event card component for home screen list
//

import SwiftUI

struct EventCard: View {
    let event: Event
    let onBellTap: () -> Void
    var index: Int = 0
    var animationKey: String = ""
    
    @State private var cardOffset: CGFloat = 50
    @State private var cardOpacity: Double = 0
    @State private var contentVisible = false
    
    private var daysRemaining: Int {
        event.getDaysRemaining()
    }
    
    private var daysPassed: Int {
        event.getDaysPassed()
    }
    
    private var progressPercentage: Double {
        event.getProgressPercentage()
    }
    
    private var stabilityPercentage: Int {
        event.getStabilityPercentage()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Section
            HStack(alignment: .top) {
                // Left: Title and Date
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(event.name)
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        if event.isDayOff {
                            DayOffBadge()
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    
                    if let date = event.nextOccurrence {
                        Text(formatDate(date))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
                
                Spacer()
                
                // Right: Percentage, Bell, Category
                VStack(alignment: .trailing, spacing: 8) {
                    Text("\(stabilityPercentage)%")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(AppColors.accentRed)
                    
                    BellButton(isEnabled: event.notificationEnabled, action: onBellTap)
                    
                    Text(event.category.displayName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.progressTrack)
                        .frame(height: 6)
                    
                    // Fill
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.accentRed)
                        .frame(width: max(0, min(CGFloat(progressPercentage) * geometry.size.width, geometry.size.width)), height: 6)
                        .animation(.easeInOut(duration: 0.6).delay(0.3), value: progressPercentage)
                }
            }
            .frame(height: 6)
            .padding(.vertical, 16)
            
            // Bottom Stats
            HStack {
                StatColumn(value: daysPassed, label: "DAYS PASSED")
                
                Spacer()
                
                StatColumn(value: daysRemaining, label: "REMAINING")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.cardBackground)
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
        )
        .offset(x: cardOffset)
        .opacity(cardOpacity)
        .onAppear {
            let delay = Double(index) * AppAnimations.cascadeDelay
            withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.6).delay(delay)) {
                cardOffset = 0
                cardOpacity = 1
            }
        }
        .onChange(of: animationKey) { _, _ in
            // Reset and animate when key changes
            cardOffset = 50
            cardOpacity = 0
            let delay = Double(index) * AppAnimations.cascadeDelay
            withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.6).delay(delay)) {
                cardOffset = 0
                cardOpacity = 1
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d, yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Subviews

struct DayOffBadge: View {
    var body: some View {
        Text("DAY OFF")
            .font(.system(size: 10, weight: .bold))
            .tracking(0.5)
            .foregroundColor(AppColors.dayOffGreen)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(AppColors.dayOffGreenLight)
            )
    }
}

struct BellButton: View {
    let isEnabled: Bool
    let action: () -> Void
    @State private var isWiggling = false
    @State private var isPressed = false
    
    var body: some View {
        Image(systemName: isEnabled ? "bell.fill" : "bell")
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(isEnabled ? .white : AppColors.iconGrey)
            .frame(width: 40, height: 40)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isEnabled ? AppColors.accentRed : Color(hex: "#F5F6F8"))
            )
            .rotationEffect(.degrees(isWiggling ? 6 : 0))
            .onTapGesture {
                // Trigger haptic
                HapticManager.light()
                // Trigger wiggle
                withAnimation(.easeInOut(duration: 0.1)) {
                    isWiggling = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isWiggling = false
                    }
                }
                action()
            }
    }
}

struct StatColumn: View {
    let value: Int
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(AppColors.primaryText)
            
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.5)
                .foregroundColor(AppColors.secondaryText)
        }
    }
}

// MARK: - Preview

#Preview {
    let event = Event(
        id: "preview",
        name: "Memorial Day",
        regions: [.unitedStates],
        category: .publicHoliday,
        isDayOff: true,
        dateRule: .nthWeekday(month: 5, weekday: 2, nth: -1),
        explanation: "Test explanation",
        ruleDescription: "Last Monday in May",
        stabilityType: .ruleBased
    )
    
    EventCard(
        event: event,
        onBellTap: {}
    )
    .padding()
    .background(AppColors.background)
}
