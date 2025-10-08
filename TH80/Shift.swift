import Foundation

struct Shift: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date
    var startTime: Date
    var endTime: Date
    var breakMinutes: Int
    var roleTag: String
    var note: String
    var repeatRule: RepeatRule
    var hourlyRate: Double
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        startTime: Date = Date(),
        endTime: Date = Calendar.current.date(byAdding: .hour, value: 8, to: Date()) ?? Date(),
        breakMinutes: Int = 30,
        roleTag: String = "Day shift",
        note: String = "",
        repeatRule: RepeatRule = .none,
        hourlyRate: Double = 20.0
    ) {
        self.id = id
        self.date = date
        self.startTime = startTime
        self.endTime = endTime
        self.breakMinutes = breakMinutes
        self.roleTag = roleTag
        self.note = note
        self.repeatRule = repeatRule
        self.hourlyRate = hourlyRate
    }
    
    // Computed properties
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
    
    var workingDuration: TimeInterval {
        max(0, duration - TimeInterval(breakMinutes * 60))
    }
    
    var workingHours: Double {
        workingDuration / 3600.0
    }
    
    var earnings: Double {
        workingHours * hourlyRate
    }
    
    var isValid: Bool {
        endTime > startTime && breakMinutes >= 0 && Double(breakMinutes) <= (duration / 60)
    }
    
    var validationError: String? {
        if endTime <= startTime {
            return "End time must be later than start time."
        }
        if breakMinutes < 0 {
            return "Break cannot be negative."
        }
        if Double(breakMinutes) > (duration / 60) {
            return "Break cannot exceed shift duration."
        }
        return nil
    }
    
    // Static role options
    static let roleOptions = ["Day shift", "Evening", "Remote", "On-site", "Split"]
    
    // Date formatting helpers
    var startTimeString: String {
        DateFormatter.timeFormatter.string(from: startTime)
    }
    
    var endTimeString: String {
        DateFormatter.timeFormatter.string(from: endTime)
    }
    
    var dateString: String {
        DateFormatter.dayFormatter.string(from: date)
    }
}

extension DateFormatter {
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
    
    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter
    }()
    
    static let weekRangeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()
}
