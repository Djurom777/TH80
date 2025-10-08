import Foundation
import SwiftUI

class StatsViewModel: ObservableObject {
    @Published var shifts: [Shift] = []
    @Published var selectedFilter: StatsFilter = .thisWeek
    @Published var badges: [Badge] = []
    
    private let storage = StorageService.shared
    private let calendar = Calendar.current
    
    init() {
        loadData()
        
        // Listen for data changes
        NotificationCenter.default.addObserver(
            forName: StorageService.dataDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.loadData()
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func loadData() {
        shifts = storage.loadShifts()
        updateBadges()
    }
    
    // MARK: - Statistics Calculations
    func weeklyHoursData() -> [WeekData] {
        let weeks = getWeeksForFilter()
        return weeks.map { weekStart in
            let weekShifts = shiftsForWeek(weekStart)
            let totalHours = weekShifts.reduce(0) { $0 + $1.workingHours }
            return WeekData(weekStart: weekStart, hours: totalHours)
        }
    }
    
    func trendsData() -> TrendsData {
        let weeks = getLast4Weeks()
        let weeklyData = weeks.map { weekStart in
            let weekShifts = shiftsForWeek(weekStart)
            let totalHours = weekShifts.reduce(0) { $0 + $1.workingHours }
            let totalEarnings = weekShifts.reduce(0) { $0 + $1.earnings }
            return (hours: totalHours, earnings: totalEarnings)
        }
        
        return TrendsData(
            weeklyHours: weeklyData.map { $0.hours },
            weeklyEarnings: weeklyData.map { $0.earnings }
        )
    }
    
    func allTimeStats() -> AllTimeStats {
        let totalHours = shifts.reduce(0) { $0 + $1.workingHours }
        let totalEarnings = shifts.reduce(0) { $0 + $1.earnings }
        let totalShifts = shifts.count
        
        // Calculate max weekly hours
        let allWeeks = getAllWeeks()
        let maxWeeklyHours = allWeeks.map { weekStart in
            shiftsForWeek(weekStart).reduce(0) { $0 + $1.workingHours }
        }.max() ?? 0
        
        return AllTimeStats(
            totalHours: totalHours,
            totalEarnings: totalEarnings,
            totalShifts: totalShifts,
            maxWeeklyHours: maxWeeklyHours
        )
    }
    
    // MARK: - Badge System
    private func updateBadges() {
        badges = []
        
        // Full Net - ≥ 40 hours/week
        let currentWeekHours = getCurrentWeekHours()
        if currentWeekHours >= 40 {
            badges.append(Badge(
                id: "full_net",
                title: "Full Net",
                description: "≥ 40 hours this week",
                icon: "chart.bar.fill",
                color: .seaGreen,
                isEarned: true
            ))
        }
        
        // Early Tide - ≥ 3 shifts starting before 8:00
        let earlyShifts = shifts.filter { shift in
            let hour = calendar.component(.hour, from: shift.startTime)
            return hour < 8
        }
        if earlyShifts.count >= 3 {
            badges.append(Badge(
                id: "early_tide",
                title: "Early Tide",
                description: "≥ 3 shifts before 8:00 AM",
                icon: "sunrise.fill",
                color: .sunsetGold,
                isEarned: true
            ))
        }
        
        // Steady Current - 2 consistent weeks
        if hasConsistentWeeks() {
            badges.append(Badge(
                id: "steady_current",
                title: "Steady Current",
                description: "2 consistent weeks",
                icon: "arrow.right.circle.fill",
                color: .primaryTeal,
                isEarned: true
            ))
        }
        
        // Calm Waters - balanced breaks
        if hasBalancedBreaks() {
            badges.append(Badge(
                id: "calm_waters",
                title: "Calm Waters",
                description: "Balanced break times",
                icon: "leaf.fill",
                color: .seaGreen,
                isEarned: true
            ))
        }
        
        // Earnings milestones
        let totalEarnings = shifts.reduce(0) { $0 + $1.earnings }
        
        if totalEarnings >= 500 {
            badges.append(Badge(
                id: "first_500",
                title: "First Catch",
                description: "Earned $500",
                icon: "dollarsign.circle.fill",
                color: .sunsetGold,
                isEarned: true
            ))
        }
        
        if totalEarnings >= 1000 {
            badges.append(Badge(
                id: "milestone_1000",
                title: "Deep Waters",
                description: "Earned $1,000",
                icon: "banknote.fill",
                color: .sunsetGold,
                isEarned: true
            ))
        }
        
        if totalEarnings >= 5000 {
            badges.append(Badge(
                id: "milestone_5000",
                title: "Ocean Master",
                description: "Earned $5,000",
                icon: "crown.fill",
                color: .sunsetGold,
                isEarned: true
            ))
        }
    }
    
    // MARK: - Helper Methods
    private func shiftsForWeek(_ weekStart: Date) -> [Shift] {
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
        let endOfWeek = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: weekEnd) ?? weekEnd
        
        return shifts.filter { shift in
            let shiftDate = calendar.startOfDay(for: shift.date)
            let weekStartDate = calendar.startOfDay(for: weekStart)
            let weekEndDate = calendar.startOfDay(for: endOfWeek)
            
            return shiftDate >= weekStartDate && shiftDate <= weekEndDate
        }
    }
    
    private func getCurrentWeekHours() -> Double {
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday == 1) ? 6 : weekday - 2
        let weekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        
        return shiftsForWeek(weekStart).reduce(0) { $0 + $1.workingHours }
    }
    
    private func hasConsistentWeeks() -> Bool {
        let weeks = getLast4Weeks()
        guard weeks.count >= 2 else { return false }
        
        let weeklyHours = weeks.map { weekStart in
            shiftsForWeek(weekStart).reduce(0) { $0 + $1.workingHours }
        }
        
        // Check if at least 2 consecutive weeks have similar hours (within 5 hours)
        for i in 0..<(weeklyHours.count - 1) {
            if abs(weeklyHours[i] - weeklyHours[i + 1]) <= 5 && weeklyHours[i] > 0 {
                return true
            }
        }
        
        return false
    }
    
    private func hasBalancedBreaks() -> Bool {
        guard !shifts.isEmpty else { return false }
        
        let averageBreak = shifts.reduce(0) { $0 + $1.breakMinutes } / shifts.count
        let balancedShifts = shifts.filter { abs($0.breakMinutes - averageBreak) <= 15 }
        
        return Double(balancedShifts.count) / Double(shifts.count) >= 0.8
    }
    
    private func getWeeksForFilter() -> [Date] {
        switch selectedFilter {
        case .thisWeek:
            return [getCurrentWeekStart()]
        case .last4Weeks:
            return getLast4Weeks()
        case .allTime:
            return getAllWeeks()
        }
    }
    
    private func getCurrentWeekStart() -> Date {
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday == 1) ? 6 : weekday - 2
        let weekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        return calendar.startOfDay(for: weekStart)
    }
    
    private func getLast4Weeks() -> [Date] {
        let currentWeekStart = getCurrentWeekStart()
        var weeks: [Date] = []
        
        for i in 0..<4 {
            if let weekStart = calendar.date(byAdding: .weekOfYear, value: -i, to: currentWeekStart) {
                weeks.append(weekStart)
            }
        }
        
        return weeks.reversed()
    }
    
    private func getAllWeeks() -> [Date] {
        guard let firstShift = shifts.min(by: { $0.date < $1.date }) else { return [] }
        
        let firstWeekStart = getWeekStart(for: firstShift.date)
        let currentWeekStart = getCurrentWeekStart()
        
        var weeks: [Date] = []
        var weekStart = firstWeekStart
        
        while weekStart <= currentWeekStart {
            weeks.append(weekStart)
            weekStart = calendar.date(byAdding: .weekOfYear, value: 1, to: weekStart) ?? weekStart
        }
        
        return weeks
    }
    
    private func getWeekStart(for date: Date) -> Date {
        let weekday = calendar.component(.weekday, from: date)
        let daysFromMonday = (weekday == 1) ? 6 : weekday - 2
        let weekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: date) ?? date
        return calendar.startOfDay(for: weekStart)
    }
}

// MARK: - Data Models
enum StatsFilter: String, CaseIterable {
    case thisWeek = "This Week"
    case last4Weeks = "Last 4 Weeks"
    case allTime = "All Time"
}

struct WeekData: Identifiable {
    let id = UUID()
    let weekStart: Date
    let hours: Double
}

struct TrendsData {
    let weeklyHours: [Double]
    let weeklyEarnings: [Double]
}

struct AllTimeStats {
    let totalHours: Double
    let totalEarnings: Double
    let totalShifts: Int
    let maxWeeklyHours: Double
}

struct Badge: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let color: Color
    let isEarned: Bool
}
