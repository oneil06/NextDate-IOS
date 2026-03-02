//
//  LaunchScreenView.swift
//  NextDate
//
//  Launch screen with fade animation
//

import SwiftUI

struct LaunchScreenView: View {
    var onAnimationComplete: (() -> Void)?
    
    @State private var textOpacity: Double = 0
    @State private var scale: CGFloat = 0.8
    @State private var backgroundOpacity: Double = 1
    @State private var viewOpacity: Double = 0
    
    var body: some View {
        ZStack {
            // Background color
            Color(red: 0.788, green: 0.345, blue: 0.337)
                .opacity(backgroundOpacity)
                .ignoresSafeArea()
            
            // NextDate text
            Text("NextDate")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
                .scaleEffect(scale)
                .opacity(textOpacity)
        }
        .opacity(viewOpacity)
        .onAppear {
            // Start with full opacity
            viewOpacity = 1
            
            // Animate text fade in with scale
            withAnimation(.easeOut(duration: 0.8)) {
                textOpacity = 1
                scale = 1
            }
            
            // Fade out everything
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    viewOpacity = 0
                    backgroundOpacity = 0
                }
            }
            
            // Notify completion
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                onAnimationComplete?()
            }
        }
    }
}

struct LaunchScreenView_Previews: PreviewProvider {
    static var previews: some View {
        LaunchScreenView()
    }
}
