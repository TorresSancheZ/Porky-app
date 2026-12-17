import SwiftUI
import SwiftData
import SharedKit

struct TagEditorView: View {
    @Binding var selection: [SharedKit.Tag]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \SharedKit.Tag.name) private var allTags: [SharedKit.Tag]

    @State private var newName = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack {
                    TextField("Nuevo tag", text: $newName)
                        .foregroundStyle(Theme.textPrimary)
                    Button("Crear") { createTag() }
                        .foregroundStyle(Theme.green)
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .glassCard(cornerRadius: 12)

                ForEach(allTags) { tag in
                    Button { toggle(tag) } label: {
                        HStack {
                            Text("#\(tag.name)")
                                .font(.system(size: 15))
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            if selection.contains(where: { $0.id == tag.id }) {
                                Image(systemName: "checkmark").foregroundStyle(Theme.green)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .glassCard(cornerRadius: 12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .porkySheet(title: "Tags")
    }

    private func toggle(_ tag: SharedKit.Tag) {
        if let index = selection.firstIndex(where: { $0.id == tag.id }) {
            selection.remove(at: index)
        } else {
            selection.append(tag)
        }
    }

    private func createTag() {
        let name = newName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let tag = SharedKit.Tag(name: name)
        context.insert(tag)
        try? context.save()
        selection.append(tag)
        newName = ""
    }
}
