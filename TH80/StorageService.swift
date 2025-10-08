import Foundation

class StorageService: ObservableObject {
    static let shared = StorageService()
    
    private let shiftsKey = "tideshift.shifts"
    private let onboardingKey = "tideshift.onboarding.completed"
    private let statsKey = "tideshift.stats"
    
    // Notification for data changes
    static let dataDidChangeNotification = Notification.Name("TideShiftDataDidChange")
    
    private init() {}
    
    // MARK: - Shifts
    func saveShifts(_ shifts: [Shift]) {
        if let encoded = try? JSONEncoder().encode(shifts) {
            UserDefaults.standard.set(encoded, forKey: shiftsKey)
            // Notify about data changes
            NotificationCenter.default.post(name: Self.dataDidChangeNotification, object: nil)
        }
    }
    
    func loadShifts() -> [Shift] {
        guard let data = UserDefaults.standard.data(forKey: shiftsKey),
              let shifts = try? JSONDecoder().decode([Shift].self, from: data) else {
            return [] // Start with empty data
        }
        return shifts
    }
    
    // MARK: - Onboarding
    func setOnboardingCompleted(_ completed: Bool) {
        UserDefaults.standard.set(completed, forKey: onboardingKey)
    }
    
    func isOnboardingCompleted() -> Bool {
        UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    // MARK: - Reset
    func resetAllData() {
        UserDefaults.standard.removeObject(forKey: shiftsKey)
        UserDefaults.standard.removeObject(forKey: statsKey)
        // Don't reset onboarding - user shouldn't see it again
    }
    
}
