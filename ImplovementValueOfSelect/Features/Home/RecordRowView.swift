import SwiftUI

struct RecordRowView: View {
    let record: Record
    let tags: [RecordTag]

    var body: some View {
        HStack(spacing: 12) {
            // 写真サムネイル
            if let photoUrl = record.photoUrl {
                AsyncImage(url: photoStorageURL(path: photoUrl)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color(.systemGray5)
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .frame(width: 60, height: 60)
                    .overlay(Image(systemName: "fork.knife").foregroundStyle(.secondary))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(record.subCategory)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(record.visitedAt, style: .date)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(record.storeName).font(.headline)
                StarRatingView(rating: record.satisfaction, size: 14)

                if !tags.isEmpty {
                    Text(tags.prefix(2).map { "#\($0.tagName)" }.joined(separator: "  "))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func photoStorageURL(path: String) -> URL? {
        let base = "https://\(Secrets.supabaseProjectID).supabase.co/storage/v1/object/public/"
        return URL(string: base + path)
    }
}
