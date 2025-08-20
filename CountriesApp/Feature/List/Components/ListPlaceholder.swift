import SwiftUI

struct ListPlaceholder: View {
    var body: some View {
        List(0..<8) { _ in
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 6).fill(.gray.opacity(0.2)).frame(width: 56, height: 36)
                VStack(alignment: .leading, spacing: 4) {
                    RoundedRectangle(cornerRadius: 4).fill(.gray.opacity(0.2)).frame(width: 140, height: 14)
                    RoundedRectangle(cornerRadius: 4).fill(.gray.opacity(0.2)).frame(width: 200, height: 12)
                    RoundedRectangle(cornerRadius: 4).fill(.gray.opacity(0.2)).frame(width: 80, height: 10)
                }
            }
            .redacted(reason: .placeholder)
        }
        .listStyle(.plain)
    }
}

#Preview {
    ListPlaceholder()
}
