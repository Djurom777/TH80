import SwiftUI

struct DayCardView: View {
    let date: Date
    let shifts: [Shift]
    let onAddShift: () -> Void
    let onEditShift: (Shift) -> Void
    let onDeleteShift: (Shift) -> Void
    let onDuplicateDay: (Date) -> Void
    let onClearDay: () -> Void
    
    @State private var showingContextMenu = false
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    private var totalHours: Double {
        shifts.reduce(0) { $0 + $1.workingHours }
    }
    
    private var totalEarnings: Double {
        shifts.reduce(0) { $0 + $1.earnings }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Day header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(dayName)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                    
                    Text(dayNumber)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(isToday ? .sunsetGold : .mainText)
                }
                
                Spacer()
                
                if !shifts.isEmpty {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(String(format: "%.1f", totalHours))h")
                            .font(.caption)
                            .foregroundColor(.seaGreen)
                        
                        Text("$\(String(format: "%.0f", totalEarnings))")
                            .font(.caption)
                            .foregroundColor(.sunsetGold)
                    }
                }
                
                Button(action: onAddShift) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.primaryTeal)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isToday ? Color.sunsetGold.opacity(0.1) : Color.darkTeal)
            )
            
            // Shifts list
            if !shifts.isEmpty {
                VStack(spacing: 8) {
                    ForEach(shifts) { shift in
                        ShiftCardView(
                            shift: shift,
                            onEdit: { onEditShift(shift) },
                            onDelete: { onDeleteShift(shift) }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.darkTeal.opacity(0.7))
                )
            } else {
                // Empty state
                VStack(spacing: 8) {
                    Image(systemName: "moon.zzz")
                        .font(.title2)
                        .foregroundColor(.secondaryText.opacity(0.5))
                    
                    Text("No shifts")
                        .font(.caption)
                        .foregroundColor(.secondaryText.opacity(0.7))
                }
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.darkTeal.opacity(0.3))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.borderColor, style: StrokeStyle(lineWidth: 1, dash: [5]))
                        )
                )
                .padding(.horizontal, 16)
            }
        }
        .contextMenu {
            Button("Duplicate Day", systemImage: "doc.on.doc") {
                // This would need a date picker, simplified for now
                onDuplicateDay(date)
            }
            
            if !shifts.isEmpty {
                Button("Clear Day", systemImage: "trash", role: .destructive) {
                    onClearDay()
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.deepOcean.opacity(0.3))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

struct ShiftCardView: View {
    let shift: Shift
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Time range
            VStack(alignment: .leading, spacing: 2) {
                Text("\(shift.startTimeString) – \(shift.endTimeString)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.mainText)
                
                if shift.breakMinutes > 0 {
                    Text("\(shift.breakMinutes)min break")
                        .font(.caption2)
                        .foregroundColor(.secondaryText)
                }
            }
            
            Spacer()
            
            // Role tag
            Text(shift.roleTag)
                .font(.caption)
                .foregroundColor(.deepOcean)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(roleTagColor(for: shift.roleTag))
                )
            
            // Earnings
            VStack(alignment: .trailing, spacing: 2) {
                Text("$\(String(format: "%.0f", shift.earnings))")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.seaGreen)
                
                Text("\(String(format: "%.1f", shift.workingHours))h")
                    .font(.caption2)
                    .foregroundColor(.secondaryText)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.deepOcean.opacity(isPressed ? 0.8 : 0.5))
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
        .onTapGesture {
            onEdit()
        }
        .onLongPressGesture(minimumDuration: 0.1, maximumDistance: 50) { pressing in
            isPressed = pressing
        } perform: {
            // Long press handled by context menu
        }
        .contextMenu {
            Button("Edit", systemImage: "pencil") {
                onEdit()
            }
            
            Button("Delete", systemImage: "trash", role: .destructive) {
                onDelete()
            }
        }
        
        // Note indicator
        if !shift.note.isEmpty {
            HStack {
                Image(systemName: "note.text")
                    .font(.caption2)
                    .foregroundColor(.sunsetGold)
                
                Text(shift.note)
                    .font(.caption2)
                    .foregroundColor(.secondaryText)
                    .lineLimit(1)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
        }
    }
    
    private func roleTagColor(for role: String) -> Color {
        switch role {
        case "Day shift":
            return .sunsetGold
        case "Evening":
            return .primaryTeal
        case "Remote":
            return .seaGreen
        case "On-site":
            return .sunsetGold.opacity(0.8)
        case "Split":
            return .primaryTeal.opacity(0.8)
        default:
            return .secondaryText
        }
    }
}

struct ShiftRowView: View {
    let shift: Shift
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Date
            VStack(alignment: .leading, spacing: 2) {
                Text(shift.dateString)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                
                Text("\(shift.startTimeString) – \(shift.endTimeString)")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.mainText)
            }
            
            Spacer()
            
            // Role and earnings
            VStack(alignment: .trailing, spacing: 2) {
                Text(shift.roleTag)
                    .font(.caption)
                    .foregroundColor(.sunsetGold)
                
                Text("$\(String(format: "%.0f", shift.earnings))")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.seaGreen)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.darkTeal)
        )
        .onTapGesture {
            onEdit()
        }
        .contextMenu {
            Button("Edit", systemImage: "pencil") {
                onEdit()
            }
            
            Button("Delete", systemImage: "trash", role: .destructive) {
                onDelete()
            }
        }
    }
}

#Preview {
    let sampleShifts = [
        Shift(
            date: Date(),
            startTime: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date(),
            endTime: Calendar.current.date(bySettingHour: 17, minute: 30, second: 0, of: Date()) ?? Date(),
            breakMinutes: 30,
            roleTag: "Day shift",
            note: "Office work",
            hourlyRate: 20.0
        )
    ]
    
    return DayCardView(
        date: Date(),
        shifts: sampleShifts,
        onAddShift: {},
        onEditShift: { _ in },
        onDeleteShift: { _ in },
        onDuplicateDay: { _ in },
        onClearDay: {}
    )
    .padding()
    .background(Color.deepOcean)
}
