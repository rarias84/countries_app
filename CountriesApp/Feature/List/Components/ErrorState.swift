import SwiftUI

struct ErrorState: View {
    let message: String
    var retry: () async -> Void

    var body: some View {
        Group {
            if #available(iOS 17.0, *) {
                VStack(spacing: 16) {
                    ContentUnavailableView(
                        "Error",
                        systemImage: "exclamationmark.triangle.fill",
                        description: Text(message)
                    )
                    Button("Retry") { Task { await retry() } }
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill").font(.largeTitle)
                    Text(message).multilineTextAlignment(.center)
                    Button("Retry") { Task { await retry() } }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

#Preview {
    ErrorState(message: "Network error. Please try again.") {}
}
