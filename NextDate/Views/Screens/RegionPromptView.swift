//
//  RegionPromptView.swift
//  NextDate
//
//  First-launch region selection prompt
//

import SwiftUI

struct RegionPromptView: View {
    @Binding var selectedRegion: Region
    @Binding var isPresented: Bool
    @State private var viewOpacity: Double = 0
    @State private var cardOffset: CGFloat = 30
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    // Don't dismiss on background tap
                }
            
            // Card
            VStack(spacing: 24) {
                // Icon
                Image(systemName: "globe")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(AppColors.accentRed)
                
                // Title
                Text("Choose Your Region")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppColors.primaryText)
                
                // Subtitle
                Text("Select your region to see accurate holiday dates")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                // Region picker buttons
                VStack(spacing: 12) {
                    ForEach(Array(Region.allCases), id: \.self) { region in
                        Button(action: {
                            HapticManager.selection()
                            selectedRegion = region
                            // Trigger events reload after region selection
                            DataStore.shared.eventsReloadTrigger += 1
                            isPresented = false
                        }) {
                            HStack {
                                Text(region.displayName)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(AppColors.primaryText)
                                
                                Spacer()
                                
                                if selectedRegion == region {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(AppColors.accentRed)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedRegion == region ? AppColors.accentRed.opacity(0.1) : Color(hex: "#F5F6F8"))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedRegion == region ? AppColors.accentRed : Color.clear, lineWidth: 2)
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // Skip button
                Button(action: {
                    HapticManager.light()
                    // Trigger events reload when skipping
                    DataStore.shared.eventsReloadTrigger += 1
                    isPresented = false
                }) {
                    Text("Skip for now")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(AppColors.secondaryText)
                }
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .padding(.top, 30)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.cardBackground)
                    .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
            )
            .padding(.horizontal, 24)
            .offset(y: cardOffset)
            .opacity(viewOpacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                viewOpacity = 1
                cardOffset = 0
            }
        }
    }
}
