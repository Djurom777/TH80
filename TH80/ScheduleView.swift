import SwiftUI

struct ScheduleView: View {
    @StateObject private var viewModel = ScheduleViewModel()
    @State private var viewMode: ViewMode = .week
    @State private var showingShiftEditor = false
    @State private var selectedShift: Shift?
    @State private var selectedDate: Date?
    
    enum ViewMode: String, CaseIterable {
        case week = "Week"
        case list = "List"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.deepOcean.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Week header
                        weekHeaderView
                        
                        // View mode switch
                        viewModeSwitchView
                        
                        // Content based on view mode
                        if viewMode == .week {
                            weekView
                        } else {
                            listView
                        }
                        
                        // Week summary
                        weekSummaryView
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
                
                // Floating Add Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            selectedDate = Date()
                            selectedShift = nil
                            showingShiftEditor = true
                        }) {
                        Image(systemName: "plus")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(.deepOcean)
                                .frame(width: 56, height: 56)
                                .background(
                                    Circle()
                                        .fill(Gradients.buttonGlow)
                                        .shadow(color: .primaryTeal.opacity(0.3), radius: 8, x: 0, y: 4)
                                )
                        }
                        .scaleEffect(1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showingShiftEditor)
                        .padding(.trailing, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showingShiftEditor) {
                ShiftEditorView(
                    shift: selectedShift,
                    date: selectedDate ?? Date(),
                    onSave: { shift in
                        if selectedShift != nil {
                            viewModel.updateShift(shift)
                        } else {
                            viewModel.addShift(shift)
                        }
                        selectedShift = nil
                        selectedDate = nil
                    },
                    onCancel: {
                        selectedShift = nil
                        selectedDate = nil
                    }
                )
            }
            .alert("TideShift", isPresented: $viewModel.showingAlert) {
                Button("OK") { }
            } message: {
                Text(viewModel.alertMessage)
            }
        }
    }
    
    private var weekHeaderView: some View {
        HStack {
            Button(action: { viewModel.navigateWeek(by: -1) }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.primaryTeal)
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                Text(viewModel.weekRangeString(for: viewModel.currentWeekStart))
                    .font(.headline)
                    .foregroundColor(.mainText)
                
                Button("Copy to next week") {
                    viewModel.copyToNextWeek()
                }
                .font(.caption)
                .foregroundColor(.sunsetGold)
            }
            
            Spacer()
            
            Button(action: { viewModel.navigateWeek(by: 1) }) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.primaryTeal)
            }
        }
        .padding(.horizontal, 8)
    }
    
    private var viewModeSwitchView: some View {
        HStack(spacing: 0) {
            ForEach(ViewMode.allCases, id: \.self) { mode in
                Button(mode.rawValue) {
                    withAnimation(.spring(response: 0.3)) {
                        viewMode = mode
                    }
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(viewMode == mode ? .deepOcean : .secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(viewMode == mode ? Color.primaryTeal : Color.clear)
                )
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.darkTeal)
        )
        .padding(.horizontal, 4)
    }
    
    private var weekView: some View {
        LazyVStack(spacing: 12) {
            ForEach(0..<7) { dayOffset in
                if let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: viewModel.currentWeekStart) {
                    DayCardView(
                        date: date,
                        shifts: viewModel.shiftsForDay(date),
                        onAddShift: {
                            selectedDate = date
                            selectedShift = nil
                            showingShiftEditor = true
                        },
                        onEditShift: { shift in
                            selectedShift = shift
                            selectedDate = nil
                            showingShiftEditor = true
                        },
                        onDeleteShift: { shift in
                            viewModel.deleteShift(shift)
                        },
                        onDuplicateDay: { sourceDate in
                            viewModel.duplicateDay(sourceDate, to: date)
                        },
                        onClearDay: {
                            viewModel.clearDay(date)
                        }
                    )
                }
            }
        }
    }
    
    private var listView: some View {
        LazyVStack(spacing: 8) {
            let weekShifts = viewModel.shiftsForWeek(viewModel.currentWeekStart)
                .sorted { $0.date < $1.date || ($0.date == $1.date && $0.startTime < $1.startTime) }
            
            ForEach(weekShifts) { shift in
                ShiftRowView(
                    shift: shift,
                    onEdit: {
                        selectedShift = shift
                        showingShiftEditor = true
                    },
                    onDelete: {
                        viewModel.deleteShift(shift)
                    }
                )
            }
            
            if weekShifts.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 48))
                        .foregroundColor(.secondaryText)
                    
                    Text("No shifts this week")
                        .font(.headline)
                        .foregroundColor(.secondaryText)
                    
                    Text("Tap the + button to add your first shift")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
            }
        }
    }
    
    private var weekSummaryView: some View {
        let stats = viewModel.weekStatistics(for: viewModel.currentWeekStart)
        
        return VStack(spacing: 16) {
            HStack {
                Text("Week Summary")
                    .font(.headline)
                    .foregroundColor(.mainText)
                
                Spacer()
                
                Button("Export") {
                    viewModel.exportWeekSummary()
                }
                .font(.subheadline)
                .foregroundColor(.sunsetGold)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatCardView(title: "Total Hours", value: String(format: "%.1f", stats.totalHours), unit: "h")
                StatCardView(title: "Average/Day", value: String(format: "%.1f", stats.averageHours), unit: "h")
                StatCardView(title: "Total Earnings", value: String(format: "%.2f", stats.totalEarnings), unit: "$")
                StatCardView(title: "Shifts", value: "\(stats.shiftCount)", unit: "")
            }
            
            if let earliestStart = stats.earliestStart, let latestEnd = stats.latestEnd {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Earliest Start")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                        Text(DateFormatter.timeFormatter.string(from: earliestStart))
                            .font(.subheadline)
                            .foregroundColor(.mainText)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Latest End")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                        Text(DateFormatter.timeFormatter.string(from: latestEnd))
                            .font(.subheadline)
                            .foregroundColor(.mainText)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.darkTeal)
        )
    }
}

struct StatCardView: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                if unit == "$" {
                    Text(unit)
                        .font(.subheadline)
                        .foregroundColor(.seaGreen)
                }
                
                Text(value)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                if unit != "$" && !unit.isEmpty {
                    Text(unit)
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.deepOcean.opacity(0.5))
        )
    }
}

#Preview {
    ScheduleView()
}
