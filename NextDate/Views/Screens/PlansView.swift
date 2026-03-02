//
//  PlansView.swift
//  NextDate
//
//  Plans list screen
//

import SwiftUI

struct PlansView: View {
    @State private var dataStore = DataStore.shared
    @State private var plans: [Plan] = []
    @State private var selectedPlan: Plan?
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background
                    .ignoresSafeArea()
                
                if plans.isEmpty {
                    EmptyPlansView()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            // Header
                            VStack(alignment: .leading, spacing: 6) {
                                Text("My Plans")
                                    .font(.system(size: 38, weight: .bold))
                                    .foregroundColor(AppColors.primaryText)
                                
                                Text("Your holiday planning")
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(AppColors.secondaryText)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            .padding(.bottom, 24)
                            
                            // Plans List
                            LazyVStack(spacing: 16) {
                                ForEach(plans) { plan in
                                    PlanCard(plan: plan) {
                                        selectedPlan = plan
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                        }
                    }
                }
            }
            .navigationDestination(item: $selectedPlan) { plan in
                PlanDetailView(plan: plan)
            }
            .onAppear {
                loadPlans()
            }
        }
    }
    
    private func loadPlans() {
        plans = dataStore.fetchPlans()
    }
}

struct EmptyPlansView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 64))
                .foregroundColor(AppColors.iconGrey)
            
            Text("No Plans Yet")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(AppColors.primaryText)
            
            Text("Create plans around holidays to maximize your time off")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

struct PlanCard: View {
    let plan: Plan
    let action: () -> Void
    
    private let calendar = Calendar.current
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                // Title and Date
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.name)
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        Text(formatDateRange())
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.iconGrey)
                }
                
                Divider()
                    .background(AppColors.cardBorder)
                
                // Stats
                HStack(spacing: 20) {
                    StatBadge(
                        icon: "briefcase.fill",
                        value: "\(plan.vacationDaysCount)",
                        label: "Vacation Days",
                        color: AppColors.dayOffGreen
                    )
                    
                    StatBadge(
                        icon: "calendar",
                        value: "\(plan.totalBreakDays)",
                        label: "Total Break",
                        color: AppColors.accentRed
                    )
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.cardBackground)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatDateRange() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return "\(formatter.string(from: plan.startDate)) - \(formatter.string(from: plan.endDate))"
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppColors.primaryText)
            
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColors.secondaryText)
        }
    }
}

#Preview {
    PlansView()
}
