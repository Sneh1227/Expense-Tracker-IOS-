import SwiftUI
import CoreData

struct AddTransactionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var amount: String = ""
    @State private var date: Date = Date()
    @State private var isExpense: Bool = true
    @State private var note: String = ""
    @State private var selectedCategory: Category?
    
    @FetchRequest(entity: Category.entity(),
                  sortDescriptors: [NSSortDescriptor(keyPath: \Category.name, ascending: true)])
    private var categories: FetchedResults<Category>
    
    @State private var showAddCategory = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Amount")) {
                    HStack {
                        TextField("Enter amount", text: $amount)
                            .keyboardType(.decimalPad)
                        Text("₹")
                            .foregroundColor(.secondary)
                    }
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
                    
                    if categories.filter({ $0.isExpense == isExpense }).isEmpty {
                        Button("Add Category") {
                            showAddCategory = true
                        }
                    }
                }
                
                Section(header: Text("Details")) {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Note (optional)", text: $note)
                }
                
                Section {
                    Button("Save Transaction") {
                        saveTransaction()
                    }
                }
                
                if let err = errorMessage {
                    Text(err).foregroundColor(.red)
                }
            }
            .navigationBarTitle("Add Transaction", displayMode: .inline)
            .navigationBarItems(leading:
                Button("Close") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .sheet(isPresented: $showAddCategory) {
                AddCategoryView()
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    private func saveTransaction() {
        guard let amt = Double(amount), amt > 0 else {
            errorMessage = "Please enter a valid amount."
            return
        }
        
        let t = Transaction(context: viewContext)
        t.id = UUID()
        t.amount = amt
        t.date = date
        t.note = note
        t.isExpense = isExpense
        t.category = selectedCategory
        
        do {
            try viewContext.save()
            amount = ""
            note = ""
            selectedCategory = nil
            errorMessage = nil
            presentationMode.wrappedValue.dismiss()
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
        }
    }
}
