import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    @State private var animateCharts = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.deepOcean.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Filter selector
                        filterSelectorView
                        
                        // Weekly hours chart
                        weeklyHoursChartView
                        
                        // Trends section
                        trendsView
                        
                        // Badges section
                        badgesView
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
            .onAppear {
                viewModel.loadData()
                withAnimation(.spring(response: 1.0, dampingFraction: 0.8).delay(0.3)) {
                    animateCharts = true
                }
            }
            .refreshable {
                viewModel.loadData()
            }
        }
    }
    
    private var filterSelectorView: some View {
        HStack(spacing: 0) {
            ForEach(StatsFilter.allCases, id: \.self) { filter in
                Button(filter.rawValue) {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.selectedFilter = filter
                    }
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(viewModel.selectedFilter == filter ? .deepOcean : .secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(viewModel.selectedFilter == filter ? Color.primaryTeal : Color.clear)
                )
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.darkTeal)
        )
        .padding(.horizontal, 4)
    }
    
    private var weeklyHoursChartView: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.headline)
                    .foregroundColor(.primaryTeal)
                
                Text("Weekly Hours")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                Spacer()
            }
            
            let weeklyData = viewModel.weeklyHoursData()
            
            if weeklyData.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 40))
                        .foregroundColor(.secondaryText.opacity(0.5))
                    
                    Text("No data available")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
                .frame(height: 120)
            } else {
                WeeklyHoursChart(data: weeklyData, animate: animateCharts)
                    .frame(height: 200)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
    
    private var trendsView: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.headline)
                    .foregroundColor(.seaGreen)
                
                Text("4-Week Trends")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                Spacer()
            }
            
            let trendsData = viewModel.trendsData()
            
            HStack(spacing: 16) {
                TrendCardView(
                    title: "Hours",
                    values: trendsData.weeklyHours,
                    color: .primaryTeal,
                    unit: "h",
                    animate: animateCharts
                )
                
                TrendCardView(
                    title: "Earnings",
                    values: trendsData.weeklyEarnings,
                    color: .sunsetGold,
                    unit: "$",
                    animate: animateCharts
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
    
    private var badgesView: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "rosette")
                    .font(.headline)
                    .foregroundColor(.sunsetGold)
                
                Text("Achievements")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.mainText)
                
                Spacer()
                
                Text("\(viewModel.badges.count)")
                    .font(.subheadline)
                    .foregroundColor(.sunsetGold)
            }
            
            if viewModel.badges.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "star.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.secondaryText.opacity(0.5))
                    
                    Text("Keep working to earn badges!")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(height: 100)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    ForEach(viewModel.badges) { badge in
                        BadgeCardView(badge: badge)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.darkTeal)
        )
    }
}

struct WeeklyHoursChart: View {
    let data: [WeekData]
    let animate: Bool
    
    private let maxHours: Double
    
    init(data: [WeekData], animate: Bool) {
        self.data = data
        self.animate = animate
        self.maxHours = max(data.map { $0.hours }.max() ?? 40, 40)
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(Array(data.enumerated()), id: \.element.id) { index, weekData in
                VStack(spacing: 8) {
                    // Bar
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.primaryTeal, Color.primaryTeal.opacity(0.6)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 24, height: animate ? (weekData.hours / maxHours) * 150 : 0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(Double(index) * 0.1), value: animate)
                    
                    // Hours label
                    Text(String(format: "%.0f", weekData.hours))
                        .font(.caption2)
                        .foregroundColor(.mainText)
                        .opacity(animate ? 1 : 0)
                        .animation(.easeOut.delay(Double(index) * 0.1 + 0.5), value: animate)
                    
                    // Week label
                    Text(DateFormatter.weekRangeFormatter.string(from: weekData.weekStart))
                        .font(.caption2)
                        .foregroundColor(.secondaryText)
                        .rotationEffect(.degrees(-45))
                        .frame(width: 40, height: 20)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct TrendCardView: View {
    let title: String
    let values: [Double]
    let color: Color
    let unit: String
    let animate: Bool
    
    private var trend: Double {
        guard values.count >= 2 else { return 0 }
        let recent = values.suffix(2)
        return recent.last! - recent.first!
    }
    
    private var isPositive: Bool {
        trend > 0
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondaryText)
            
            // Mini line chart
            MiniLineChart(values: values, color: color, animate: animate)
                .frame(height: 40)
            
            // Trend indicator
            HStack(spacing: 4) {
                Image(systemName: isPositive ? "arrow.up.right" : trend < 0 ? "arrow.down.right" : "minus")
                    .font(.caption)
                    .foregroundColor(isPositive ? .seaGreen : trend < 0 ? .dangerRed : .secondaryText)
                
                Text("\(unit == "$" ? unit : "")\(String(format: "%.1f", abs(trend)))\(unit == "$" ? "" : unit)")
                    .font(.caption)
                    .foregroundColor(.mainText)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.deepOcean.opacity(0.5))
        )
    }
}

struct MiniLineChart: View {
    let values: [Double]
    let color: Color
    let animate: Bool
    
    @State private var animationProgress: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            if values.count >= 2 {
                let maxValue = values.max() ?? 1
                let minValue = values.min() ?? 0
                let range = max(maxValue - minValue, 1)
                
                Path { path in
                    for (index, value) in values.enumerated() {
                        let x = CGFloat(index) / CGFloat(values.count - 1) * geometry.size.width
                        let y = geometry.size.height - (CGFloat(value - minValue) / CGFloat(range)) * geometry.size.height
                        
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .trim(from: 0, to: animationProgress)
                .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .onAppear {
                    if animate {
                        withAnimation(.easeInOut(duration: 1.0).delay(0.5)) {
                            animationProgress = 1.0
                        }
                    } else {
                        animationProgress = 1.0
                    }
                }
            }
        }
    }
}

struct BadgeCardView: View {
    let badge: Badge
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: badge.icon)
                .font(.title2)
                .foregroundColor(badge.color)
                .scaleEffect(isAnimating ? 1.1 : 1.0)
                .animation(.spring(response: 0.5, dampingFraction: 0.6).repeatForever(autoreverses: true), value: isAnimating)
            
            Text(badge.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.mainText)
                .multilineTextAlignment(.center)
            
            Text(badge.description)
                .font(.caption)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(badge.color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(badge.color.opacity(0.3), lineWidth: 1)
                )
        )
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0...1)) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    StatsView()
}
