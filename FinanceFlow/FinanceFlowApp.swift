import SwiftUI
import Foundation
import SwiftData

@main
struct FinanceFlowApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Minus.self, Plus.self])
    }
}
