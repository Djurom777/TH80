//
//  ContentView.swift
//  TH80
//
//  Created by IGOR on 29/09/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var showingOnboarding = false
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            if showingOnboarding {
                OnboardingView(isPresented: $showingOnboarding)
                    .transition(.opacity)
            } else {
                mainAppView
            }
        }
        .onAppear {
            checkOnboardingStatus()
        }
        .animation(.easeInOut(duration: 0.5), value: showingOnboarding)
    }
    
    private var mainAppView: some View {
        TabView(selection: $selectedTab) {
            ScheduleView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Schedule")
                }
                .tag(0)
            
            StatsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Statistics")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
                .tag(2)
        }
        .accentColor(.primaryTeal)
        .preferredColorScheme(.dark)
        .background(Color.deepOcean.ignoresSafeArea())
    }
    
    private func checkOnboardingStatus() {
        showingOnboarding = !StorageService.shared.isOnboardingCompleted()
    }
}

#Preview {
    ContentView()
}
