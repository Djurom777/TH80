import SwiftUI

struct SettingsView: View {
    @StateObject private var scheduleViewModel = ScheduleViewModel()
    @StateObject private var statsViewModel = StatsViewModel()
    @State private var showingResetAlert = false
    @State private var showingResetConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.deepOcean.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // App info section
                        appInfoSection
                        
                        // All-time statistics
                        allTimeStatsSection
                        
                        // Data management
                        dataManagementSection
                        
                        // About section
                        aboutSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
            .onAppear {
                scheduleViewModel.loadShifts()
                statsViewModel.loadData()
            }
        }
        .alert("Reset Progress", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetProgress()
            }
        } message: {
            Text("This will permanently delete all your shifts, statistics, and earnings data. This action cannot be undone.")
        }
        .alert("Progress Reset", isPresented: $showingResetConfirmation) {
            Button("OK") { }
        } message: {
            Text("All data has been reset successfully.")
        }
    }
    
    private var appInfoSection: some View {
        VStack(spacing: 16) {
            // App icon and name
            VStack(spacing: 12) {
                Image(systemName: "waves.and.sun")
                    .font(.system(size: 60))
                    .foregroundColor(.primaryTeal)
                    .background(
                        Circle()
                            .fill(Color.primaryTeal.opacity(0.2))
                            .frame(width: 100, height: 100)
                    )
                
                VStack(spacing: 4) {
                    Text("TideShift Planner")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.mainText)
                    
                    Text("Version 1.0")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
            }
            .padding(.vertical, 20)
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
    
    private var allTimeStatsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.pie.fill")
                    .font(.headline)
                    .foregroundColor(.sunsetGold)
                
                Text("All-Time Totals")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                Spacer()
            }
            
            let allTimeStats = statsViewModel.allTimeStats()
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatTileView(
                    title: "Total Hours",
                    value: String(format: "%.1f", allTimeStats.totalHours),
                    unit: "h",
                    color: .primaryTeal
                )
                
                StatTileView(
                    title: "Total Earnings",
                    value: String(format: "%.2f", allTimeStats.totalEarnings),
                    unit: "$",
                    color: .seaGreen
                )
                
                StatTileView(
                    title: "Total Shifts",
                    value: "\(allTimeStats.totalShifts)",
                    unit: "",
                    color: .sunsetGold
                )
                
                StatTileView(
                    title: "Max Weekly",
                    value: String(format: "%.1f", allTimeStats.maxWeeklyHours),
                    unit: "h",
                    color: .primaryTeal
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
    
    private var dataManagementSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "externaldrive.fill")
                    .font(.headline)
                    .foregroundColor(.dangerRed)
                
                Text("Data Management")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                SettingsRowView(
                    icon: "arrow.clockwise.circle.fill",
                    title: "Reset Progress",
                    subtitle: "Delete all shifts and statistics",
                    color: .dangerRed,
                    action: {
                        showingResetAlert = true
                    }
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
    
    private var aboutSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(.headline)
                    .foregroundColor(.primaryTeal)
                
                Text("About")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("TideShift Planner helps you organize your work schedule, track your hours, and calculate your earnings with a beautiful aquatic-themed interface.")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
                    .lineLimit(nil)
                
                Text("Features:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                    .padding(.top, 8)
                
                VStack(alignment: .leading, spacing: 6) {
                    FeatureRowView(text: "Weekly schedule management")
                    FeatureRowView(text: "Smart shift repeats and patterns")
                    FeatureRowView(text: "Automatic earnings calculation")
                    FeatureRowView(text: "Statistics and achievement badges")
                    FeatureRowView(text: "Export week summaries")
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
    
    private func resetProgress() {
        StorageService.shared.resetAllData()
        scheduleViewModel.loadShifts()
        statsViewModel.loadData()
        showingResetConfirmation = true
    }
}

struct StatTileView: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                if unit == "$" {
                    Text(unit)
                        .font(.subheadline)
                        .foregroundColor(color)
                }
                
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.mainText)
                
                if unit != "$" && !unit.isEmpty {
                    Text(unit)
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct SettingsRowView: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.mainText)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.deepOcean.opacity(0.5))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FeatureRowView: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.seaGreen)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.secondaryText)
            
            Spacer()
        }
    }
}

#Preview {
    SettingsView()
}
