import SwiftUI
import Charts
internal import Combine


enum ExpenseCategory: String, CaseIterable, Codable {
    case crypto = "Crypto"
    case tech = "Tech Gear"
    case entertainment = "Cyber Club"
    case food = "Noodles & Food"
    case transport = "Hover Taxi"
    
    var color: Color {
        switch self {
        case .crypto: return Color(hex: "#00f0ff")
        case .tech: return Color(hex: "#ff007f")
        case .entertainment: return Color(hex: "#9d00ff")
        case .food: return Color(hex: "#ffaa00")
        case .transport: return Color(hex: "#00ff66")
        }
    }
    
    var icon: String {
        switch self {
        case .crypto: return "bitcoinsign.circle.fill"
        case .tech: return "cpu.fill"
        case .entertainment: return "gamecontroller.fill"
        case .food: return "cup.and.saucer.fill"
        case .transport: return "bolt.car.fill"
        }
    }
}

struct Expense: Identifiable, Codable {
    var id = UUID()
    let amount: Double
    let note: String
    let category: ExpenseCategory
    let date: Date
}


class BudgetViewModel: ObservableObject {
    @Published var expenses: [Expense]
    @Published var totalBudget: Double
    
    init() {
        // 1. Mərhələ: Bütün dəyişənlərə ilkin dəyər verilir
        self.expenses = []
        self.totalBudget = 5000.0
        
        // 2. Mərhələ: Artıq obyekt tam hazırdır, metodu təhlükəsiz çağıra bilərik
        generateMockData()
    }
    
    var totalSpent: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
    
    var remainingBudget: Double {
        totalBudget - totalSpent
    }
    
    func addExpense(amount: Double, note: String, category: ExpenseCategory) {
        let newExpense = Expense(amount: amount, note: note, category: category, date: Date())
        expenses.insert(newExpense, at: 0)
    }
    
    private func generateMockData() {
        expenses = [
            Expense(amount: 120.0, note: "RTX 5090 Installment", category: .tech, date: Date().addingTimeInterval(-86400 * 2)),
            Expense(amount: 45.5, note: "Solana gas fees", category: .crypto, date: Date().addingTimeInterval(-86400)),
            Expense(amount: 85.0, note: "Synthwave Concert", category: .entertainment, date: Date()),
            Expense(amount: 25.0, note: "Ramen Diner", category: .food, date: Date())
        ]
    }
}


struct ContentView: View {
    @StateObject private var viewModel = BudgetViewModel()
    @State private var showAddExpense = false
    
    let bgGradient = LinearGradient(
        colors: [Color(hex: "#0B0813"), Color(hex: "#160F29")],
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                bgGradient.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // MARK: - Header / Balans Paneli
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TOTAL REMAINING")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                                .tracking(2)
                            
                            Text("$\(viewModel.remainingBudget, specifier: "%.2f")")
                                .font(.system(size: 36, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .neonGlow(color: Color(hex: "#00f0ff"), radius: 5)
                        }
                        Spacer()
                        
                        Button(action: { showAddExpense.toggle() }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: "#0B0813"))
                                .padding()
                                .background(Color(hex: "#ff007f"))
                                .clipShape(Circle())
                                .neonGlow(color: Color(hex: "#ff007f"), radius: 10)
                        }
                    }
                    .padding(.horizontal)
                    
                    // MARK: - Neon Analitika Qrafiki (Swift Charts - Optimizasiya edildi)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("ANALYTICS (CURRENT WEEK)")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                            .tracking(1.5)
                            .padding(.horizontal)
                        
                        Chart(viewModel.expenses) { (expense: Expense) in
                            BarMark(
                                x: .value("Day", expense.date, unit: .day),
                                y: .value("Amount", expense.amount)
                            )
                            .foregroundStyle(expense.category.color)
                            .cornerRadius(4)
                        }
                        .chartYAxis {
                            AxisMarks { _ in
                                // stroke() əvəzinə grid line dizaynı custom stroke və rəng ilə belə verilir:
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                                    .foregroundStyle(Color.white.opacity(0.05))
                                
                                AxisValueLabel()
                                    .foregroundStyle(Color.gray)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel().foregroundStyle(Color.gray)
                            }
                        }
                        .frame(height: 180)
                        .padding()
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "#9d00ff").opacity(0.2), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal)
                    
                    // MARK: - Son Əməliyyatların Siyahısı
                    VStack(alignment: .leading, spacing: 12) {
                        Text("RECENT TRANSACTIONS")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                            .tracking(1.5)
                            .padding(.horizontal)
                        
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.expenses) { expense in
                                    ExpenseRow(expense: expense)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.top)
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView(viewModel: viewModel)
            }
        }
    }
}



struct ExpenseRow: View {
    let expense: Expense
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: expense.category.icon)
                .font(.title3)
                .foregroundColor(expense.category.color)
                .frame(width: 44, height: 44)
                .background(expense.category.color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(expense.category.color.opacity(0.3), lineWidth: 1)
                )
                .neonGlow(color: expense.category.color, radius: 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.note)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text(expense.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("-$\(expense.amount, specifier: "%.2f")")
                .font(.system(.body, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .padding()
        .background(Color.white.opacity(0.02))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct AddExpenseView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: BudgetViewModel
    
    @State private var amount: String = ""
    @State private var note: String = ""
    @State private var selectedCategory: ExpenseCategory = .tech
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#120B24"), Color(hex: "#080512")],
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Text("NEW TRANSACTION")
                        .font(.headline)
                        .fontWeight(.black)
                        .foregroundColor(.white)
                        .tracking(2)
                    Spacer()
                    Button("CANCEL") { dismiss() }
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
                .padding(.horizontal)
                .padding(.top)
                
                VStack(spacing: 8) {
                    Text("AMOUNT ($)")
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .tracking(1)
                    
                    TextField("0.00", text: $amount)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 48, weight: .black, design: .monospaced))
                        .foregroundColor(selectedCategory.color)
                        .multilineTextAlignment(.center)
                        .neonGlow(color: selectedCategory.color, radius: 5)
                }
                .padding(.vertical)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("TRANSACTION NOTE")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    
                    TextField("What did you buy?", text: $note)
                        .padding()
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                }
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("SELECT CATEGORY")
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(ExpenseCategory.allCases, id: \.self) { category in
                                Button(action: { selectedCategory = category }) {
                                    HStack {
                                        Image(systemName: category.icon)
                                        Text(category.rawValue)
                                    }
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 16)
                                    .background(selectedCategory == category ? category.color : Color.white.opacity(0.04))
                                    .foregroundColor(selectedCategory == category ? Color(hex: "#0B0813") : .white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(category.color.opacity(0.4), lineWidth: selectedCategory == category ? 0 : 1)
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    if let doubleAmount = Double(amount), !note.isEmpty {
                        viewModel.addExpense(amount: doubleAmount, note: note, category: selectedCategory)
                        dismiss()
                    }
                }) {
                    Text("EXECUTE TRANSACTION")
                        .font(.subheadline)
                        .fontWeight(.black)
                        .foregroundColor(Color(hex: "#0B0813"))
                        .tracking(1.5)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedCategory.color)
                        .cornerRadius(14)
                        .neonGlow(color: selectedCategory.color, radius: 8)
                }
                .padding(.horizontal)
                .disabled(amount.isEmpty || note.isEmpty)
                .opacity(amount.isEmpty || note.isEmpty ? 0.5 : 1)
            }
        }
    }
}



extension Color {
    init(hex: String) {
        let hexClean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hexClean).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hexClean.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 1, 1, 1)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

struct NeonGlowModifier: ViewModifier {
    var color: Color
    var radius: CGFloat = 8
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.8), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.4), radius: radius * 1.5, x: 0, y: 0)
    }
}

extension View {
    func neonGlow(color: Color, radius: CGFloat = 8) -> some View {
        self.modifier(NeonGlowModifier(color: color, radius: radius))
    }
}


#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
