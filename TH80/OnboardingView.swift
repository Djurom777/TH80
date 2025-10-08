import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var animationOffset: CGFloat = 0
    @Binding var isPresented: Bool
    
    private let pages = [
        OnboardingPage(
            title: "Plan Your Week",
            description: "Create and organize your work schedule with smart time management tools",
            icon: "calendar.badge.plus",
            color: Color.primaryTeal
        ),
        OnboardingPage(
            title: "Smart Repeats",
            description: "Set up recurring shifts and patterns to save time on scheduling",
            icon: "repeat.circle.fill",
            color: Color.sunsetGold
        ),
        OnboardingPage(
            title: "Track & Earn",
            description: "Monitor your hours, view statistics, and calculate your earnings automatically",
            icon: "chart.line.uptrend.xyaxis",
            color: Color.seaGreen
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            Gradients.oceanGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(
                            page: pages[index],
                            animationOffset: animationOffset
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: currentPage)
                
                // Bottom controls
                VStack(spacing: 24) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color.sunsetGold : Color.secondaryText.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(index == currentPage ? 1.2 : 1.0)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }
                    
                    // Navigation buttons
                    HStack(spacing: 16) {
                        if currentPage > 0 {
                            Button("Back") {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                    currentPage -= 1
                                    animationOffset = -50
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    animationOffset = 0
                                }
                            }
                            .foregroundColor(.secondaryText)
                            .font(.system(size: 16, weight: .medium))
                        }
                        
                        Spacer()
                        
                        Button(currentPage == pages.count - 1 ? "Get Started" : "Next") {
                            if currentPage == pages.count - 1 {
                                // Complete onboarding
                                StorageService.shared.setOnboardingCompleted(true)
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                    isPresented = false
                                }
                            } else {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                    currentPage += 1
                                    animationOffset = 50
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    animationOffset = 0
                                }
                            }
                        }
                        .foregroundColor(.deepOcean)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Gradients.buttonGlow)
                        )
                        .scaleEffect(currentPage == pages.count - 1 ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            // Initial animation
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
                animationOffset = 0
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let animationOffset: CGFloat
    
    @State private var iconScale: CGFloat = 0.8
    @State private var textOpacity: Double = 0
    @State private var chartBars: [CGFloat] = [0.3, 0.6, 0.4, 0.8, 0.5]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                Spacer(minLength: 60)
                
                // Icon with animation
                ZStack {
                    Circle()
                        .fill(page.color.opacity(0.2))
                        .frame(width: 120, height: 120)
                        .scaleEffect(iconScale)
                    
                    Image(systemName: page.icon)
                        .font(.system(size: 50, weight: .medium))
                        .foregroundColor(page.color)
                        .scaleEffect(iconScale)
                    
                    // Special animation for chart icon
                    if page.icon == "chart.line.uptrend.xyaxis" {
                        HStack(spacing: 4) {
                            ForEach(0..<chartBars.count, id: \.self) { index in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(page.color.opacity(0.6))
                                    .frame(width: 6, height: chartBars[index] * 30)
                                    .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(Double(index) * 0.1), value: chartBars[index])
                            }
                        }
                        .offset(y: 10)
                    }
                }
                .offset(x: animationOffset * 0.3)
                
                // Text content
                VStack(spacing: 16) {
                    Text(page.title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.mainText)
                        .multilineTextAlignment(.center)
                        .opacity(textOpacity)
                        .offset(x: animationOffset * 0.5)
                    
                    Text(page.description)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .opacity(textOpacity)
                        .offset(x: animationOffset * 0.7)
                }
                .padding(.horizontal, 32)
                
                Spacer(minLength: 100)
            }
        }
        .onAppear {
            // Animate elements on appear
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                iconScale = 1.0
            }
            
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                textOpacity = 1.0
            }
            
            // Animate chart bars
            if page.icon == "chart.line.uptrend.xyaxis" {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    chartBars = [0.4, 0.7, 0.5, 0.9, 0.6]
                }
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}
