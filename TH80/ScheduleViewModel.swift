import Foundation
import SwiftUI

class ScheduleViewModel: ObservableObject {
    @Published var shifts: [Shift] = []
    @Published var currentWeekStart: Date
    @Published var selectedShift: Shift?
    @Published var showingShiftEditor = false
    @Published var showingAlert = false
    @Published var alertMessage = ""
    
    private let storage = StorageService.shared
    private let exportService = ExportService.shared
    private let calendar = Calendar.current
    
    init() {
        // Set current week start to Monday
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday == 1) ? 6 : weekday - 2
        self.currentWeekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        
        loadShifts()
    }
    
    // MARK: - Data Management
    func loadShifts() {
        shifts = storage.loadShifts()
    }
    
    func saveShifts() {
        storage.saveShifts(shifts)
    }
    
    // MARK: - Shift Management
    func addShift(_ shift: Shift) {
        if validateShift(shift) {
            shifts.append(shift)
            saveShifts()
            showAlert("Shift saved.")
        }
    }
    
    func updateShift(_ shift: Shift) {
        if validateShift(shift) {
            if let index = shifts.firstIndex(where: { $0.id == shift.id }) {
                shifts[index] = shift
                saveShifts()
                showAlert("Shift updated.")
            }
        }
    }
    
    func deleteShift(_ shift: Shift) {
        shifts.removeAll { $0.id == shift.id }
        saveShifts()
        showAlert("Shift deleted.")
    }
    
    func duplicateShift(_ shift: Shift, to date: Date) {
        var newShift = shift
        newShift.date = date
        
        // Adjust times to the new date
        let timeComponents = calendar.dateComponents([.hour, .minute], from: shift.startTime)
        if let newStartTime = calendar.date(bySettingHour: timeComponents.hour ?? 9, 
                                          minute: timeComponents.minute ?? 0, 
                                          second: 0, of: date) {
            newShift.startTime = newStartTime
            
            let duration = shift.endTime.timeIntervalSince(shift.startTime)
            newShift.endTime = newStartTime.addingTimeInterval(duration)
        }
        
        addShift(newShift)
    }
    
    // MARK: - Week Navigation
    func navigateWeek(by weeks: Int) {
        if let newWeekStart = calendar.date(byAdding: .weekOfYear, value: weeks, to: currentWeekStart) {
            currentWeekStart = newWeekStart
        }
    }
    
    func copyToNextWeek() {
        let currentWeekShifts = shiftsForWeek(currentWeekStart)
        guard !currentWeekShifts.isEmpty else {
            showAlert("No shifts to copy.")
            return
        }
        
        let nextWeekStart = calendar.date(byAdding: .weekOfYear, value: 1, to: currentWeekStart) ?? currentWeekStart
        
        for shift in currentWeekShifts {
            let dayOffset = calendar.dateComponents([.day], from: currentWeekStart, to: shift.date).day ?? 0
            if let newDate = calendar.date(byAdding: .day, value: dayOffset, to: nextWeekStart) {
                duplicateShift(shift, to: newDate)
            }
        }
        
        showAlert("Week copied to next week.")
    }
    
    // MARK: - Day Management
    func clearDay(_ date: Date) {
        let dayShifts = shiftsForDay(date)
        for shift in dayShifts {
            deleteShift(shift)
        }
        showAlert("Day cleared.")
    }
    
    func duplicateDay(_ sourceDate: Date, to targetDate: Date) {
        let dayShifts = shiftsForDay(sourceDate)
        for shift in dayShifts {
            duplicateShift(shift, to: targetDate)
        }
        showAlert("Day duplicated.")
    }
    
    // MARK: - Data Queries
    func shiftsForWeek(_ weekStart: Date) -> [Shift] {
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
        return shifts.filter { shift in
            shift.date >= weekStart && shift.date <= weekEnd
        }
    }
    
    func shiftsForDay(_ date: Date) -> [Shift] {
        return shifts.filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.startTime < $1.startTime }
    }
    
    // MARK: - Week Statistics
    func weekStatistics(for weekStart: Date) -> WeekStatistics {
        let weekShifts = shiftsForWeek(weekStart)
        
        let totalHours = weekShifts.reduce(0) { $0 + $1.workingHours }
        let totalEarnings = weekShifts.reduce(0) { $0 + $1.earnings }
        let averageHours = totalHours / 7.0
        
        let earliestStart = weekShifts.min(by: { $0.startTime < $1.startTime })?.startTime
        let latestEnd = weekShifts.max(by: { $0.endTime < $1.endTime })?.endTime
        
        return WeekStatistics(
            totalHours: totalHours,
            averageHours: averageHours,
            totalEarnings: totalEarnings,
            earliestStart: earliestStart,
            latestEnd: latestEnd,
            shiftCount: weekShifts.count
        )
    }
    
    // MARK: - Export
    func exportWeekSummary() {
        let summary = exportService.exportWeekSummary(shifts: shifts, weekStart: currentWeekStart)
        exportService.copyToClipboard(summary)
        showAlert("Week summary copied.")
    }
    
    // MARK: - Validation
    private func validateShift(_ shift: Shift) -> Bool {
        guard shift.isValid else {
            showAlert(shift.validationError ?? "Invalid shift.")
            return false
        }
        
        // Check for overlaps
        let dayShifts = shiftsForDay(shift.date).filter { $0.id != shift.id }
        for existingShift in dayShifts {
            if shiftsOverlap(shift, existingShift) {
                showAlert("Overlapping shifts detected.")
                return false
            }
        }
        
        return true
    }
    
    private func shiftsOverlap(_ shift1: Shift, _ shift2: Shift) -> Bool {
        return shift1.startTime < shift2.endTime && shift2.startTime < shift1.endTime
    }
    
    // MARK: - Helpers
    private func showAlert(_ message: String) {
        alertMessage = message
        showingAlert = true
    }
    
    func weekRangeString(for weekStart: Date) -> String {
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
        let formatter = DateFormatter.weekRangeFormatter
        return "\(formatter.string(from: weekStart)) – \(formatter.string(from: weekEnd))"
    }
}

struct WeekStatistics {
    let totalHours: Double
    let averageHours: Double
    let totalEarnings: Double
    let earliestStart: Date?
    let latestEnd: Date?
    let shiftCount: Int
}
