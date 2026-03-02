//
//  RegionSelectionSheet.swift
//  NextDate
//
//  Region selection bottom sheet
//

import SwiftUI

struct RegionSelectionSheet: View {
    @Binding var selectedRegion: Region
    @Environment(\.dismiss) private var dismiss
    @State private var sheetOffset: CGFloat = 50
    @State private var sheetOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag Handle
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color(hex: "#D1D5DB"))
                .frame(width: 40, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 20)
            
            // Header
            HStack {
                Text("Select Region")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppColors.primaryText)
                
                Spacer()
                
                Button(action: {
                    HapticManager.light()
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColors.primaryText)
                        .frame(width: 36, height: 36)
                        .background(
                            Circle()
                                .fill(Color(hex: "#F3F4F6"))
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .sheetTransition()
            
            // Region List
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(Array(Region.allCases.enumerated()), id: \.element) { index, region in
                        RegionRow(
                            region: region,
                            isSelected: selectedRegion == region
                        ) {
                            HapticManager.selection()
                            selectedRegion = region
                            dismiss()
                        }
                        .sheetTransition()
                        .padding(.top, index == 0 ? 2 : 0)
                    }
                }
                .padding(.horizontal, 20)
            }
            
            Spacer()
        }
        .background(AppColors.background)
        .presentationDetents([.height(480)])
        .presentationDragIndicator(.hidden)
        .offset(y: sheetOffset)
        .opacity(sheetOpacity)
        .onAppear {
            withAnimation(AppAnimations.easeOut) {
                sheetOffset = 0
                sheetOpacity = 1
            }
        }
    }
}

struct RegionRow: View {
    let region: Region
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(region.flag)
                    .font(.system(size: 28))
                
                Text(region.name)
                    .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(AppColors.primaryText)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.accentRed)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? AppColors.accentRedLight : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? AppColors.accentRed : AppColors.cardBorder, lineWidth: isSelected ? 1.5 : 1)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    RegionSelectionSheet(selectedRegion: .constant(.jamaica))
}
