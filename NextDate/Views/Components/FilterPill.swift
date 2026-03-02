//
//  FilterPill.swift
//  NextDate
//
//  Filter pill component for region and days off filters
//

import SwiftUI

struct FilterPill: View {
    var icon: String?
    let text: String
    let isActive: Bool
    let action: () -> Void
    @State private var isPressed = false
    @State private var activeScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: {
            HapticManager.light()
            withAnimation(AppAnimations.springBouncy) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(AppAnimations.springBouncy) {
                    isPressed = false
                }
            }
            action()
        }) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .medium))
                }
                Text(text)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(isActive ? .white : AppColors.primaryText)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .scaleEffect(isPressed ? 0.97 : activeScale)
            .background(
                Capsule()
                    .fill(isActive ? AppColors.accentRed : Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
        .onChange(of: isActive) { oldValue, newValue in
            // Animate when toggle state changes
            if oldValue != newValue {
                withAnimation(AppAnimations.springBouncy) {
                    activeScale = 0.92
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(AppAnimations.springBouncy) {
                        activeScale = 1.0
                    }
                }
            }
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        FilterPill(
            icon: "mappin",
            text: "🇯🇲 Jamaica",
            isActive: false,
            action: {}
        )
        
        FilterPill(
            icon: "calendar",
            text: "Days Off",
            isActive: true,
            action: {}
        )
    }
    .padding()
    .background(AppColors.background)
}
