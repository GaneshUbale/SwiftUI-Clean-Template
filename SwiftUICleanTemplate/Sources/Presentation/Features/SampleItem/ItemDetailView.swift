import SwiftUI

struct ItemDetailView: View {
    @Binding private var item: Item

    init(item: Binding<Item>) {
        self._item = item
    }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.largeTitle)
                .foregroundStyle(item.isCompleted ? .green : .secondary)

            Text(item.title)
                .font(.title2)

            Toggle("Completed", isOn: $item.isCompleted)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Item Details")
    }
}
