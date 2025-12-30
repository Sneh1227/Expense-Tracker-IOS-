import SwiftUI
import CoreData

struct EditTransactionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @ObservedObject var transaction: Transaction
    
    @FetchRequest(
        entity: Category.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Category.name, ascending: true)]
    ) private var categories: FetchedResults<Category>
    
    @State private var amount: String = ""
    @State private var note: String = ""
    @State private var date: Date = Date()
    @State private var isExpense: Bool = true
    @State private var selectedCategory: Category?
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Amount")) {
                    TextField("Enter amount", text: $amount)
                        .keyboardType(.decimalPad)
                }
                
                Section(header: Text("Type & Category")) {
                    Picker("Type", selection: $isExpense) {
                        Text("Expense").tag(true)
                        Text("Income").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    Picker(selection: $selectedCategory, label: Text("Category")) {
                        Text("Select category").tag(Category?.none)
                        ForEach(categories.filter { $0.isExpense == isExpense }, id: \.self) { c in
                            Text(c.name ?? "Unknown").tag(Optional(c))
                        }
                    }
                }
                
                Section(header: Text("Details")) {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Note (optional)", text: $note)
                }
            }
            .navigationBarTitle("Edit Transaction", displayMode: .inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    saveChanges()
                }
            )
            .onAppear {
                amount = String(transaction.amount)
                note = transaction.note ?? ""
                date = transaction.date ?? Date()
                isExpense = transaction.isExpense
                selectedCategory = transaction.category
            }
        }
    }
    
    private func saveChanges() {
        guard let amt = Double(amount), amt > 0 else { return }
        
        transaction.amount = amt
        transaction.note = note
        transaction.date = date
        transaction.isExpense = isExpense
        transaction.category = selectedCategory
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            print("Failed to update transaction: \(error.localizedDescription)")
        }
    }
}
