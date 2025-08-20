import SwiftUI

struct FlagView: View {
    let urlString: String?

    var body: some View {
        if let urlString, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    Rectangle().fill(.gray.opacity(0.2)).redacted(reason: .placeholder)
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Rectangle().fill(.gray.opacity(0.2)).overlay(Image(systemName: "photo"))
                @unknown default:
                    Rectangle().fill(.gray.opacity(0.2))
                }
            }
        } else {
            Rectangle().fill(.gray.opacity(0.2))
        }
    }
}
