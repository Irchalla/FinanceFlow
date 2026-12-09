import SwiftUI
import Combine
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Minus.date, order: .reverse) private var expenses: [Minus]
    @Query(sort: \Plus.date, order: .reverse) private var incomes: [Plus]
    @State private var showAddTransaction: Bool = false
    
    var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.price }
    }
    var totalIncomes: Double {
        incomes.reduce(0) { $0 + $1.price }
    }
    var balance: Double {
        totalIncomes - totalExpenses
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    //MARK: Главная карточка баланса
                    VStack(spacing: 12) {
                        Text("Текущий баланс")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text(formattedCurrency(balance))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(balance >= 0 ? .primary : .red)
                        
                        HStack(spacing: 16) {
                            //MARK: Доходы
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.up.right.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.title3)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Доходы")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Text(formattedCurrency(totalIncomes))
                                        .font(.system(.footnote, design: .rounded).bold())
                                        .foregroundColor(.primary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(12)
                            
                            //MARK: Расходы
                                HStack(spacing: 12) {
                                    Image(systemName: "arrow.down.right.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title3)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Расходы")
                                        
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                        Text(formattedCurrency(totalExpenses))
                                            .font(.system(.footnote, design: .rounded).bold())
                                            .foregroundColor(.primary)
                                    }
                                    
                            }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(12)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                        .padding(.horizontal)
                        
                        
                        .navigationTitle("FinanceFlow")
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button(action: { showAddTransaction = true }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .sheet(isPresented: $showAddTransaction) {
                            AddTransaction { newExpense in
                                modelContext.insert(newExpense)
                            } onAddIncome: { newIncome in
                                modelContext.insert(newIncome)
                            }
                        }
                        
                    }
                }
                
                
                // Диаграмма расходов
                ExpenseDiagramView(expenses: expenses)
                
                //MARK: Список последних транзакций расходов
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("История расходов")
                            .font(.headline)
                        Spacer()
                        Text("\(expenses.count) операций")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    
                    if expenses.isEmpty {
                        Text("Список операций пуст")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 20)
                    } else {
                        VStack(spacing: 8) {
                            ForEach(expenses) { item in
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(ExpenseCategoryHelper.color(for: item.category).opacity(0.15))
                                            .frame(width: 40, height: 40)
                                        Image(systemName: ExpenseCategoryHelper.icon(for: item.category))
                                            .foregroundColor(ExpenseCategoryHelper.color(for: item.category))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Text(item.category)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text("-\(formattedCurrency(item.price))")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.red)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(14)
                                
                                //ф-ия уд-я
                                .contextMenu {
                                    Button(role: .destructive) {
                                        deleteExpense(item)
                                    } label: {
                                        Label("Удалить", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 24)
            }
            .padding(.vertical)
        }
    }
    private func deleteExpense(_ expense: Minus) {
        withAnimation {
            modelContext.delete(expense)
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
    
struct AddTransaction: View {
    @Environment(\.dismiss) private var dismiss
    
    var onAddExpense: ((Minus) -> Void)?
    var onAddIncome: ((Plus) -> Void)?
    
    @State private var transactionType: Int = 0
    @State private var name: String = ""
    @State private var selectedCategory: String = "Еда"
    @State private var inputSumText: String = ""
    
    let minusCategories = ["Еда", "Транспорт", "Одежда", "Развлечения", "Подарок", "Благотворительность", "Спорт", "Дом", "Здоровье", "Покупки"]
    let plusCategories = ["Зарплата", "Подарки", "Премия", "Инвестиции"]
    
    //MARK: Окно ввода
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Тип операции", selection: $transactionType) {
                        Text("Расход").tag(0)
                        Text("Доход").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: transactionType) { _, newValue in
                        if newValue == 0 {
                            selectedCategory = minusCategories.first ?? "Еда"
                        } else {
                            selectedCategory = plusCategories.first ?? "Зарплата"
                        }
                    }
                }
                
                Section(header: Text("Детали транзакции")) {
                    TextField("Название (например: Обед в кафе)", text: $name)
                    
                    Picker("Категория", selection: $selectedCategory) {
                        let categories = transactionType == 0 ? minusCategories : plusCategories
                        ForEach(categories, id: \.self) { category in
                            HStack {
                                Text(category)
                            }
                            .tag(category)
                        }
                    }
                    
                    HStack {
                        Text("Сумма (₽)")
                        Spacer()
                        TextField("0", text: $inputSumText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                Section {
                    Button(action: saveTransaction) {
                        Text("Сохранить")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .listRowBackground(Color.blue)
                    .disabled(inputSumText.isEmpty || Double(inputSumText.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
            .navigationTitle("Новая операция")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveTransaction() {
        guard let amount = Double(inputSumText.replacingOccurrences(of: ",", with: ".")), amount > 0 else {
            return
        }
        
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? selectedCategory : name
        
        if transactionType == 0 {
            let newExpense = Minus(name: title, category: selectedCategory, price: amount)
            onAddExpense?(newExpense)
        } else {
            let newIncome = Plus(name: title, category: selectedCategory, price: amount)
            onAddIncome?(newIncome)
        }
        
        dismiss()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Minus.self, Plus.self], inMemory: true)
}
