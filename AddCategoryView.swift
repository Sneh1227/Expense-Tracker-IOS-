import SwiftUI
import CoreData

struct AddCategoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var isExpense = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Category Name")) {
                    TextField("Enter name", text: $name)
                }
                Section(header: Text("Type")) {
                    Picker("Type", selection: $isExpense) {
                        Text("Expense").tag(true)
                        Text("Income").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                if let err = errorMessage {
                    Text(err)
                        .foregroundColor(.red)
                }

                Section {
                    Button("Save") {
                        saveCategory()
                    }
                }
            }
            .navigationBarTitle("Add Category", displayMode: .inline)
            .navigationBarItems(leading: Button("Close") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }

    private func saveCategory() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            errorMessage = "Please enter a valid name."
            return
        }
        
        // Check duplicates by name and type
        let request: NSFetchRequest<Category> = Category.fetchRequest()
        request.predicate = NSPredicate(format: "name ==[c] %@ AND isExpense == %@", trimmed, NSNumber(value: isExpense))
        
        do {
            let exists = try viewContext.fetch(request)
            if !exists.isEmpty {
                errorMessage = "This category already exists."
                return
            }
        } catch {
            print("Duplicate check failed: \(error.localizedDescription)")
        }

        let newCategory = Category(context: viewContext)
        newCategory.id = UUID()
        newCategory.name = trimmed
        newCategory.isExpense = isExpense
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            errorMessage = "Save failed: \(error.localizedDescription)"
        }
    }
}
