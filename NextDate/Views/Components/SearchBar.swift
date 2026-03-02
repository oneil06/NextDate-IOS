//
//  SearchBar.swift
//  NextDate
//
//  Search bar component with focus state styling
//

import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    @FocusState var isFocused: Bool
    let placeholder: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(AppColors.iconGrey)
            
            TextField(placeholder, text: $text)
                .font(.system(size: 16))
                .foregroundColor(AppColors.primaryText)
                .focused($isFocused)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(AppColors.iconGrey)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isFocused ? AppColors.accentRed : AppColors.cardBorder, lineWidth: isFocused ? 1.5 : 1)
                )
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        SearchBar(
            text: .constant(""),
            placeholder: "Search events..."
        )
        
        SearchBar(
            text: .constant("Holiday"),
            placeholder: "Search events..."
        )
    }
    .padding()
    .background(AppColors.background)
}
