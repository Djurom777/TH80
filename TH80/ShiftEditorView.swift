import SwiftUI

struct ShiftEditorView: View {
    let shift: Shift?
    let date: Date
    let onSave: (Shift) -> Void
    let onCancel: () -> Void
    
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var breakMinutes: Int
    @State private var selectedRole: String
    @State private var note: String
    @State private var hourlyRate: String
    @State private var repeatRule: RepeatRule
    
    @State private var showingValidationError = false
    @State private var validationMessage = ""
    
    @Environment(\.dismiss) private var dismiss
    
    init(shift: Shift?, date: Date, onSave: @escaping (Shift) -> Void, onCancel: @escaping () -> Void) {
        self.shift = shift
        self.date = date
        self.onSave = onSave
        self.onCancel = onCancel
        
        if let shift = shift {
            _startTime = State(initialValue: shift.startTime)
            _endTime = State(initialValue: shift.endTime)
            _breakMinutes = State(initialValue: shift.breakMinutes)
            _selectedRole = State(initialValue: shift.roleTag)
            _note = State(initialValue: shift.note)
            _hourlyRate = State(initialValue: String(format: "%.2f", shift.hourlyRate))
            _repeatRule = State(initialValue: shift.repeatRule)
        } else {
            let calendar = Calendar.current
            let defaultStart = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: date) ?? date
            let defaultEnd = calendar.date(bySettingHour: 17, minute: 30, second: 0, of: date) ?? date
            
            _startTime = State(initialValue: defaultStart)
            _endTime = State(initialValue: defaultEnd)
            _breakMinutes = State(initialValue: 30)
            _selectedRole = State(initialValue: "Day shift")
            _note = State(initialValue: "")
            _hourlyRate = State(initialValue: "20.00")
            _repeatRule = State(initialValue: .none)
        }
    }
    
    private var isEditing: Bool {
        shift != nil
    }
    
    private var calculatedEarnings: Double {
        let rate = Double(hourlyRate) ?? 0
        let duration = endTime.timeIntervalSince(startTime)
        let workingDuration = max(0, duration - TimeInterval(breakMinutes * 60))
        let workingHours = workingDuration / 3600.0
        return workingHours * rate
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.deepOcean.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Date header
                        VStack(spacing: 8) {
                            Text(isEditing ? "Edit Shift" : "New Shift")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.mainText)
                            
                            Text(DateFormatter.dayFormatter.string(from: shift?.date ?? date))
                                .font(.subheadline)
                                .foregroundColor(.secondaryText)
                        }
                        .padding(.top, 20)
                        
                        // Time section
                        VStack(spacing: 16) {
                            SectionHeaderView(title: "Time", icon: "clock")
                            
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Start Time")
                                        .font(.subheadline)
                                        .foregroundColor(.secondaryText)
                                    
                                    DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
                                        .datePickerStyle(.compact)
                                        .colorScheme(.dark)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("End Time")
                                        .font(.subheadline)
                                        .foregroundColor(.secondaryText)
                                    
                                    DatePicker("", selection: $endTime, displayedComponents: .hourAndMinute)
                                        .datePickerStyle(.compact)
                                        .colorScheme(.dark)
                                }
                            }
                            
                            // Break duration
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Break Duration")
                                    .font(.subheadline)
                                    .foregroundColor(.secondaryText)
                                
                                HStack {
                                    Stepper(value: $breakMinutes, in: 0...120, step: 15) {
                                        Text("\(breakMinutes) minutes")
                                            .foregroundColor(.mainText)
                                    }
                                    .accentColor(.primaryTeal)
                                }
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.darkTeal)
                        )
                        
                        // Role section
                        VStack(spacing: 16) {
                            SectionHeaderView(title: "Role", icon: "person.badge")
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                                ForEach(Shift.roleOptions, id: \.self) { role in
                                    Button(role) {
                                        selectedRole = role
                                    }
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(selectedRole == role ? .deepOcean : .mainText)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(selectedRole == role ? Color.primaryTeal : Color.deepOcean.opacity(0.5))
                                    )
                                }
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.darkTeal)
                        )
                        
                        // Rate and earnings section
                        VStack(spacing: 16) {
                            SectionHeaderView(title: "Rate & Earnings", icon: "dollarsign.circle")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Hourly Rate")
                                    .font(.subheadline)
                                    .foregroundColor(.secondaryText)
                                
                                HStack {
                                    Text("$")
                                        .font(.title3)
                                        .foregroundColor(.sunsetGold)
                                    
                                    TextField("20.00", text: $hourlyRate)
                                        .keyboardType(.decimalPad)
                                        .font(.title3)
                                        .foregroundColor(.mainText)
                                        .textFieldStyle(.plain)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.deepOcean.opacity(0.5))
                                )
                            }
                            
                            // Earnings preview
                            HStack {
                                Text("Estimated Earnings:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondaryText)
                                
                                Spacer()
                                
                                Text("$\(String(format: "%.2f", calculatedEarnings))")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.seaGreen)
                            }
                            .padding(.top, 8)
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.darkTeal)
                        )
                        
                        // Note section
                        VStack(spacing: 16) {
                            SectionHeaderView(title: "Note", icon: "note.text")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Optional note")
                                        .font(.subheadline)
                                        .foregroundColor(.secondaryText)
                                    
                                    Spacer()
                                    
                                    Text("\(note.count)/120")
                                        .font(.caption)
                                        .foregroundColor(.secondaryText.opacity(0.7))
                                }
                                
                                TextField("Add a note...", text: $note)
                                    .font(.body)
                                    .foregroundColor(.mainText)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.deepOcean.opacity(0.5))
                                    )
                                    .onChange(of: note) { newValue in
                                        if newValue.count > 120 {
                                            note = String(newValue.prefix(120))
                                        }
                                    }
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.darkTeal)
                        )
                        
                        // Action buttons
                        VStack(spacing: 12) {
                            Button("Save Shift") {
                                saveShift()
                            }
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.deepOcean)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Gradients.buttonGlow)
                            )
                            
                            Button("Cancel") {
                                onCancel()
                                dismiss()
                            }
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(.secondaryText)
                        }
                        .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Validation Error", isPresented: $showingValidationError) {
            Button("OK") { }
        } message: {
            Text(validationMessage)
        }
    }
    
    private func saveShift() {
        // Validate input
        guard endTime > startTime else {
            showValidationError("End time must be later than start time.")
            return
        }
        
        let duration = endTime.timeIntervalSince(startTime)
        guard Double(breakMinutes) <= (duration / 60) else {
            showValidationError("Break cannot exceed shift duration.")
            return
        }
        
        guard let rate = Double(hourlyRate), rate > 0 else {
            showValidationError("Please enter a valid hourly rate.")
            return
        }
        
        // Create or update shift
        let newShift = Shift(
            date: shift?.date ?? date,
            startTime: startTime,
            endTime: endTime,
            breakMinutes: breakMinutes,
            roleTag: selectedRole,
            note: note,
            repeatRule: repeatRule,
            hourlyRate: rate
        )
        
        onSave(newShift)
        dismiss()
    }
    
    private func showValidationError(_ message: String) {
        validationMessage = message
        showingValidationError = true
    }
}

struct SectionHeaderView: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundColor(.primaryTeal)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.mainText)
            
            Spacer()
        }
    }
}

#Preview {
    ShiftEditorView(
        shift: nil,
        date: Date(),
        onSave: { _ in },
        onCancel: { }
    )
}
