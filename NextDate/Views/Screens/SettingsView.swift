//
//  SettingsView.swift
//  NextDate
//
//  Settings screen with legal links for App Store compliance
//

import SwiftUI

struct SettingsView: View {
    @State private var showFeedbackSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // App Info Section
                    VStack(spacing: 12) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 60))
                            .foregroundColor(AppColors.accentRed)
                        
                        Text("NextDate")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        Text("Never miss what matters")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        Text("Version 1.0.0")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .padding(.vertical, 30)
                    
                    // Legal Section
                    VStack(spacing: 0) {
                        SettingsRow(
                            icon: "doc.text",
                            title: "Privacy Policy",
                            subtitle: "View our privacy practices",
                            action: {
                                openURL("https://example.com/privacy")
                            }
                        )
                        
                        Divider()
                            .background(AppColors.cardBorder)
                        
                        SettingsRow(
                            icon: "doc.plaintext",
                            title: "Terms of Service",
                            subtitle: "View our terms and conditions",
                            action: {
                                openURL("https://example.com/terms")
                            }
                        )
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(AppColors.cardBackground)
                            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
                    )
                    
                    // Feedback Section
                    VStack(spacing: 0) {
                        SettingsRow(
                            icon: "envelope",
                            title: "Share Feedback",
                            subtitle: "Help us improve the app",
                            action: {
                                showFeedbackSheet = true
                            }
                        )
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(AppColors.cardBackground)
                            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
                    )
                    
                    // Footer
                    VStack(spacing: 8) {
                        Text("NextDate helps you track holidays and plan around important dates.")
                            .font(.system(size: 14))
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                        
                        Text("© 2026 NextDate. All rights reserved.")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.secondaryText.opacity(0.7))
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .background(AppColors.background.ignoresSafeArea())
            #if canImport(UIKit)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
            #endif
            .sheet(isPresented: $showFeedbackSheet) {
                FeedbackSheetView(isPresented: $showFeedbackSheet)
            }
        }
    }
    
    private func openURL(_ urlString: String) {
        #if canImport(UIKit)
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
        #endif
    }
}

struct FeedbackSheetView: View {
    @Binding var isPresented: Bool
    @State private var rating = 0
    @State private var feedbackText = ""
    @State private var showThankYou = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if showThankYou {
                    // Thank You View
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(AppColors.accentRed)
                        
                        Text("Thank You!")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(AppColors.primaryText)
                        
                        Text("We appreciate your feedback.")
                            .font(.system(size: 16))
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    // Feedback Form
                    Text("How would you rate your experience?")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.primaryText)
                        .padding(.top, 20)
                    
                    // Star Rating
                    HStack(spacing: 12) {
                        ForEach(1...5, id: \.self) { star in
                            Button(action: {
                                rating = star
                            }) {
                                Image(systemName: star <= rating ? "star.fill" : "star")
                                    .font(.system(size: 40))
                                    .foregroundColor(star <= rating ? Color(hex: "#FFD700") : AppColors.iconGrey)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // Feedback Text
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tell us more (optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        ZStack(alignment: .topLeading) {
                            if feedbackText.isEmpty {
                                Text("Share your thoughts...")
                                    .font(.system(size: 16))
                                    .foregroundColor(AppColors.secondaryText.opacity(0.6))
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 8)
                            }
                            
                            TextField("", text: $feedbackText, axis: .vertical)
                                .lineLimit(3...5)
                                .padding(4)
                        }
                        .frame(height: 100)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "#F6F7FA"))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(AppColors.cardBorder, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Submit Button
                    Button(action: submitFeedback) {
                        Text("Submit Feedback")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(AppColors.accentRed)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Feedback")
            #if canImport(UIKit)
            .navigationBarTitleDisplayMode(.large)
            .navigationBarHidden(true)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    private func submitFeedback() {
        // Show thank you message
        withAnimation {
            showThankYou = true
        }
        
        // Close after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isPresented = false
            // Reset for next time
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                rating = 0
                feedbackText = ""
                showThankYou = false
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppColors.accentRedLight)
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(AppColors.accentRed)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(AppColors.primaryText)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.iconGrey)
            }
            .padding(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
}
