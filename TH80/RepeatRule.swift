import Foundation

enum RepeatRule: Codable, Equatable {
    case none
    case weekly
    case biWeekly
    case monthly
    case custom([Weekday])
    
    var displayName: String {
        switch self {
        case .none:
            return "No Repeat"
        case .weekly:
            return "Weekly"
        case .biWeekly:
            return "Bi-Weekly"
        case .monthly:
            return "Monthly"
        case .custom(let weekdays):
            if weekdays.isEmpty {
                return "Custom"
            }
            let names = weekdays.map { $0.shortName }.joined(separator: ", ")
            return "Custom (\(names))"
        }
    }
    
    static var allCases: [RepeatRule] {
        return [.none, .weekly, .biWeekly, .monthly, .custom([])]
    }
}

enum Weekday: Int, Codable, CaseIterable {
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7
    
    var name: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }
    
    var shortName: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        }
    }
}
