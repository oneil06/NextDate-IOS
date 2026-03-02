//
//  PlanDetailView.swift
//  NextDate
//
//  Plan detail screen with sharing
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct PlanDetailView: View {
    let plan: Plan
    @Environment(\.dismiss) private var dismiss
    @State private var dataStore = DataStore.shared
    @State private var showShareSheet = false
    @State private var showDeleteConfirmation = false
    
    private let calendar = Calendar.current
    
    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Back Button
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(AppColors.primaryText)
                                .frame(width: 44, height: 44)
                                .background(
                                    Circle()
                                        .fill(Color.white)
                                        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
                                )
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                    // Title Section
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.name)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        Text(formatDateRange())
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    
                    // Summary Cards
                    HStack(spacing: 12) {
                        SummaryCard(
                            value: "\(plan.vacationDaysCount)",
                            label: "Vacation Days Used",
                            color: AppColors.dayOffGreen,
                            icon: "briefcase.fill"
                        )
                        
                        SummaryCard(
                            value: "\(plan.totalBreakDays)",
                            label: "Total Break",
                            color: AppColors.accentRed,
                            icon: "calendar"
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Days Breakdown
                    InfoCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("BREAKDOWN")
                                .font(.system(size: 12, weight: .semibold))
                                .tracking(0.5)
                                .foregroundColor(AppColors.secondaryText)
                            
                            VStack(spacing: 10) {
                                ForEach(plan.getBreakdown()) { day in
                                    DayRow(day: day)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Notes
                    if let notes = plan.notes, !notes.isEmpty {
                        InfoCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("NOTES")
                                    .font(.system(size: 12, weight: .semibold))
                                    .tracking(0.5)
                                    .foregroundColor(AppColors.secondaryText)
                                
                                Text(notes)
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundColor(AppColors.primaryText)
                                    .lineSpacing(4)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        // Share Button
                        Button(action: { showShareSheet = true }) {
                            HStack(spacing: 10) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 18))
                                Text("Share Plan")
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
                        
                        // Delete Button
                        Button(action: { showDeleteConfirmation = true }) {
                            HStack(spacing: 10) {
                                Image(systemName: "trash")
                                    .font(.system(size: 18))
                                Text("Delete Plan")
                                    .font(.system(size: 17, weight: .semibold))
                            }
                            .foregroundColor(AppColors.accentRed)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppColors.accentRedLight)
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
                .padding(.bottom, 30)
            }
        }
        #if os(iOS)
        .navigationBarHidden(true)
        #endif
        #if canImport(UIKit)
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [plan.generateShareText()])
        }
        #endif
        .alert("Delete Plan?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deletePlan()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }
    
    private func formatDateRange() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return "\(formatter.string(from: plan.startDate)) - \(formatter.string(from: plan.endDate))"
    }
    
    private func deletePlan() {
        dataStore.deletePlan(plan)
        dismiss()
    }
}

// MARK: - Subviews

struct SummaryCard: View {
    let value: String
    let label: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
        )
    }
}

struct DayRow: View {
    let day: PlanDay
    
    private let calendar = Calendar.current
    
    var body: some View {
        HStack {
            // Date
            Text(formatDate(day.date))
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(AppColors.primaryText)
            
            Spacer()
            
            // Type Badge
            Text(day.type.displayName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(day.type == .weekend ? AppColors.secondaryText : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(day.type.color.opacity(day.type == .weekend ? 0.2 : 1))
                )
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Share Sheet

#if canImport(UIKit)
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif

#Preview {
    let plan = Plan(
        name: "Memorial Day Break",
        startDate: Date(),
        endDate: Calendar.current.date(byAdding: .day, value: 4, to: Date())!,
        notes: "Going to the beach with family!",
        vacationDays: []
    )
    
    PlanDetailView(plan: plan)
}
