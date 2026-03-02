//
//  EventDetailView.swift
//  NextDate
//
//  Event detail screen with countdown and forecast
//

import SwiftUI

struct EventDetailView: View {
    let event: Event
    @State private var showPlanSheet = false
    @State private var viewOpacity: Double = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Title Section
                VStack(alignment: .leading, spacing: 6) {
                    Text(event.name)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(AppColors.primaryText)
                    
                    Text(event.category.displayName.uppercased())
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(1)
                        .foregroundColor(AppColors.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .slideInFromTrailing(delay: 0.03)
                
                // Info Cards
                if let date = event.nextOccurrence {
                    DateCard(date: date)
                        .padding(.horizontal, 20)
                        .slideInFromTrailing(delay: 0.06)
                }
                
                StabilityCard(stabilityType: event.stabilityType)
                    .padding(.horizontal, 20)
                    .slideInFromTrailing(delay: 0.09)
                
                ExplanationCard(
                    explanation: event.explanation,
                    ruleDescription: event.ruleDescription
                )
                .padding(.horizontal, 20)
                .slideInFromTrailing(delay: 0.12)
                
                CountdownCard(event: event)
                    .padding(.horizontal, 20)
                    .slideInFromTrailing(delay: 0.15)
                
                ForecastCard(event: event)
                    .padding(.horizontal, 20)
                    .slideInFromTrailing(delay: 0.18)
                
                AboutCard(
                    aboutText: event.explanation,
                    eventType: event.category.displayName,
                    regions: event.regionsDisplay
                )
                .padding(.horizontal, 20)
                .slideInFromTrailing(delay: 0.21)
                
                // Plan Button
                Button(action: {
                    HapticManager.medium()
                    showPlanSheet = true
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 18))
                        Text("Plan Around This Date")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppColors.accentRed)
                            .shadow(color: AppColors.accentRed.opacity(0.4), radius: 12, x: 0, y: 4)
                    )
                }
                .buttonStyle(PressableCardStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                .slideInFromTrailing(delay: 0.24)
            }
            .padding(.bottom, 30)
        }
        .background(AppColors.background.ignoresSafeArea())
        .opacity(viewOpacity)
        .onAppear {
            withAnimation(AppAnimations.easeOut) {
                viewOpacity = 1
            }
        }
        #if canImport(UIKit)
        .sheet(isPresented: $showPlanSheet) {
            if let date = event.nextOccurrence {
                CreatePlanView(eventId: event.id, eventName: event.name, eventDate: date)
            }
        }
        #endif
    }
}

#Preview {
    let event = Event(
        id: "preview",
        name: "Memorial Day",
        regions: [.unitedStates],
        category: .publicHoliday,
        isDayOff: true,
        dateRule: .nthWeekday(month: 5, weekday: 2, nth: -1),
        explanation: "Memorial Day is observed on the last Monday in May, ensuring a three-day weekend to honor military personnel who died in service.",
        ruleDescription: "Last Monday in May",
        stabilityType: .ruleBased
    )
    
    EventDetailView(event: event)
}
