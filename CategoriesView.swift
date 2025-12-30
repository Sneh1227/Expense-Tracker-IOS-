import SwiftUI
import CoreData

struct CategoriesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var categories: [Category] = []
    @State private var showAddCategory = false

    var body: some View {
        NavigationView {
            List {
                if categories.isEmpty {
                    Text("No categories yet.\nTap + to add one.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    ForEach(categories, id: \.id) { cat in
                        HStack {
                            Image(systemName: cat.isExpense ? "minus.circle.fill" : "plus.circle.fill")
                                .foregroundColor(cat.isExpense ? .red : .green)
                            Text(cat.name ?? "Unnamed")
                                .font(.system(size: 18, weight: .medium))
                        }
                    }
                    .onDelete(perform: deleteCategory)
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationBarTitle("Categories")
            .navigationBarItems(trailing:
                Button(action: { showAddCategory = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            )
            .sheet(isPresented: $showAddCategory, onDismiss: loadCategories) {
                AddCategoryView()
                    .environment(\.managedObjectContext, viewContext)
            }
            .onAppear(perform: loadCategories)
        }
    }

    private func loadCategories() {
        let request: NSFetchRequest<Category> = Category.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        do {
            categories = try viewContext.fetch(request)
        } catch {
            print("Fetch failed: \(error.localizedDescription)")
        }
    }

    private func deleteCategory(at offsets: IndexSet) {
        for index in offsets {
            let cat = categories[index]
            viewContext.delete(cat)
        }
        try? viewContext.save()
        loadCategories()
    }
}
