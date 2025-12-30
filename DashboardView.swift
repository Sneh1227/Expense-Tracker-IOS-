import SwiftUI
import CoreData

struct DashboardView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        entity: Transaction.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Transaction.date, ascending: false)]
    ) private var transactions: FetchedResults<Transaction>
    
    @State private var showEditSheet = false
    @State private var selectedTransaction: Transaction?
    
    private var totalExpense: Double {
        transactions.filter { $0.isExpense }.map { $0.amount }.reduce(0, +)
    }
    private var totalIncome: Double {
        transactions.filter { !$0.isExpense }.map { $0.amount }.reduce(0, +)
    }

    var body: some View {
        NavigationView {
            VStack(alignment: .leading) {
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Total Income: ₹\(Int(totalIncome))")
                        .foregroundColor(.green)
                    Text("Total Expense: ₹\(Int(totalExpense))")
                        .foregroundColor(.red)
                    Text("Balance: ₹\(Int(totalIncome - totalExpense))")
                        .fontWeight(.bold)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.top)
                
                List {
                    ForEach(transactions) { t in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(t.note?.isEmpty == false ? t.note! : "No note")
                                    .font(.headline)
                                Spacer()
                                Text("₹\(Int(t.amount))")
                                    .foregroundColor(t.isExpense ? .red : .green)
                                    .fontWeight(.bold)
                            }
                            
                            Text(t.category?.name ?? "No category")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Text(dateFormatter.string(from: t.date ?? Date()))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedTransaction = t
                            showEditSheet = true
                        }
                    }
                    .onDelete(perform: deleteTransaction)
                }
                .listStyle(PlainListStyle())
            }
            .navigationBarTitle("Dashboard")
            .toolbar {
                EditButton()
            }
            .sheet(item: $selectedTransaction) { transaction in
                EditTransactionView(transaction: transaction)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    private func deleteTransaction(at offsets: IndexSet) {
        for index in offsets {
            viewContext.delete(transactions[index])
        }
        do {
            try viewContext.save()
        } catch {
            print("Failed to delete: \(error.localizedDescription)")
        }
    }
}

private let dateFormatter: DateFormatter = {
    let df = DateFormatter()
    df.dateStyle = .medium
    return df
}()
