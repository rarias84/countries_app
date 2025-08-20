import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    var onDebouncedCommit: () async -> Void
    @State private var task: Task<Void, Never>?

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
            TextField("Search", text: $text)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .onChange(of: text) { _ in
                    scheduleDebounced()
                }
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }

    private func scheduleDebounced() {
        task?.cancel()
        task = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000)
            await onAfterDelay()
        }
    }

    private func onAfterDelay() async {
        let count = text.trimmingCharacters(in: .whitespacesAndNewlines).count
        guard count == 0 || count >= 2 else {
            return
        }
        await onDebouncedCommit()
    }
}
