import Foundation
import SwiftUI
import SwiftData

@Model
final class Minus: Identifiable, Hashable {
    var id: UUID
    var name: String
    var category: String
    var price: Double
    var note: String
    var date: Date
    
    init(id: UUID = UUID(), name: String, category: String, price: Double, description: String = "", date: Date = Date()) {
        self.id = id
        self.name = name
        self.category = category
        self.price = price
        self.note = description
        self.date = date
    }
    
    var Name: String {
        return name
    }
}

@Model
final class Plus: Identifiable, Hashable {
    var id: UUID
    var name: String
    var category: String
    var price: Double
    var note: String
    var date: Date
    
    init(id: UUID = UUID(), name: String, category: String, price: Double, description: String = "", date: Date = Date()) {
        self.id = id
        self.name = name
        self.category = category
        self.price = price
        self.note = description
        self.date = date
    }
    
    var Name: String {
        return name
    }
}

struct CategoryExpense: Identifiable, Hashable {
    let id = UUID()
    let category: String
    let amount: Double
    let color: Color
    let icon: String
}

struct ExpenseCategoryHelper {
    static func color(for category: String) -> Color {
        switch category {
        case "Еда": return .orange
        case "Транспорт": return .blue
        case "Одежда": return .purple
        case "Развлечения": return .pink
        case "Подарок": return .red
        case "Благотворительность": return .green
        case "Спорт": return .mint
        case "Дом": return .yellow
        case "Здоровье": return .teal
        case "Покупки": return .indigo
        default: return .gray
        }
    }
    
    static func icon(for category: String) -> String {
        switch category {
        case "Еда": return "fork.knife"
        case "Транспорт": return "car.fill"
        case "Одежда": return "tshirt.fill"
        case "Развлечения": return "film.fill"
        case "Подарок": return "gift.fill"
        case "Благотворительность": return "heart.fill"
        case "Спорт": return "sportscourt.fill"
        case "Дом": return "house.fill"
        case "Здоровье": return "cross.case.fill"
        case "Покупки": return "bag.fill"
        default: return "creditcard.fill"
        }
    }
}

//MARK: Начальные данные для примера
extension Minus {
    static let sampleExpenses: [Minus] = [
        Minus(name: "Продукты в супермаркете", category: "Еда", price: 4500.0),
        Minus(name: "Кафе и кофе", category: "Еда", price: 1800.0),
        Minus(name: "Заправка авто", category: "Транспорт", price: 3200.0),
        Minus(name: "Такси", category: "Транспорт", price: 1200.0),
        Minus(name: "Кинотеатр и подписки", category: "Развлечения", price: 2100.0),
        Minus(name: "Новые кроссовки", category: "Одежда", price: 6500.0),
        Minus(name: "Коммунальные услуги", category: "Дом", price: 5400.0),
        Minus(name: "Аптека", category: "Здоровье", price: 1300.0)
    ]
}


