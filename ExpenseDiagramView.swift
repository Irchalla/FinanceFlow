import SwiftUI
import Charts

enum ChartStyle: String, CaseIterable, Identifiable {
    case donut = "Круговая"
    case bar = "Столбцы"
    
    var id: String { self.rawValue }
}

struct ExpenseDiagramView: View {
    let expenses: [Minus]
    @State private var selectedChartStyle: ChartStyle = .donut
    @State private var selectedCategory: String? = nil
    
    var categoryExpenses: [CategoryExpense] {
        let grouped = Dictionary(grouping: expenses) { $0.category }
        return grouped.map { (category, items) in
            let total = items.reduce(0) { $0 + $1.price }
            return CategoryExpense(
                category: category,
                amount: total,
                color: ExpenseCategoryHelper.color(for: category),
                icon: ExpenseCategoryHelper.icon(for: category)
            )
        }
        .sorted { $0.amount > $1.amount }
    }
    
    var totalAmount: Double {
        expenses.reduce(0) { $0 + $1.price }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Диаграмма расходов")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("Всего: \(formattedCurrency(totalAmount))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Picker("Тип диаграммы", selection: $selectedChartStyle) {
                    ForEach(ChartStyle.allCases) { style in
                        Text(style.rawValue).tag(style)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 160)
            }
            .padding(.horizontal)
            
            if categoryExpenses.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.pie.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.gray.opacity(0.4))
                    Text("Расходы отсутствуют")
                        .font(.callout)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                .padding(.horizontal)
            } else {
                VStack {
                    ZStack {
                        Chart(categoryExpenses) { item in
                            switch selectedChartStyle {
                            case .donut:
                                SectorMark(
                                    angle: .value("Расходы", item.amount),
                                    innerRadius: .ratio(0.62),
                                    outerRadius: selectedCategory == item.category ? .inset(-6) : .inset(0),
                                    angularInset: 1.5
                                )
                                .cornerRadius(6)
                                .foregroundStyle(item.color)
                                .opacity(selectedCategory == nil || selectedCategory == item.category ? 1.0 : 0.4)
                                
                            case .bar:
                                BarMark(
                                    x: .value("Категория", item.category),
                                    y: .value("Сумма", item.amount)
                                )
                                .cornerRadius(8)
                                .foregroundStyle(item.color)
                                .opacity(selectedCategory == nil || selectedCategory == item.category ? 1.0 : 0.4)
                            }
                        }
                        .chartAngleSelection(value: $selectedCategory)
                        .frame(height: 220)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedChartStyle)
                        .animation(.easeInOut(duration: 0.2), value: selectedCategory)
                        
                        if selectedChartStyle == .donut {
                            VStack(spacing: 2) {
                                if let selectedCat = selectedCategory,
                                   let item = categoryExpenses.first(where: { $0.category == selectedCat }) {
                                    Text(item.category)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(formattedCurrency(item.amount))
                                        .font(.system(.callout, design: .rounded).bold())
                                        .foregroundColor(.primary)
                                } else {
                                    Text("Расходы")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(formattedCurrency(totalAmount))
                                        .font(.system(.callout, design: .rounded).bold())
                                        .foregroundColor(.primary)
                                }
                            }
                            .allowsHitTesting(false)
                        }
                    }
                    .padding(.vertical, 8)
                    
                    LazyVStack(spacing: 10) {
                        ForEach(categoryExpenses) { item in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(item.color.opacity(0.15))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: item.icon)
                                        .foregroundColor(item.color)
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.category)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    let percentage = totalAmount > 0 ? (item.amount / totalAmount) * 100 : 0
                                    Text("\(String(format: "%.1f", percentage))%")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text(formattedCurrency(item.amount))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedCategory == item.category ? item.color.opacity(0.1) : Color(.secondarySystemBackground))
                            )
                            .onTapGesture {
                                withAnimation {
                                    if selectedCategory == item.category {
                                        selectedCategory = nil
                                    } else {
                                        selectedCategory = item.category
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                .padding(.horizontal)
            }
        }
    }
    
    private func formattedCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₽"
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value)) ₽"
    }
}

#Preview {
    ExpenseDiagramView(expenses: Minus.sampleExpenses)
}
