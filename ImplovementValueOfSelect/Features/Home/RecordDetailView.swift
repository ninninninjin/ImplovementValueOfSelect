import SwiftUI

struct RecordDetailView: View {
    let recordId: UUID
    @State private var record: Record?
    @State private var tags: [RecordTag] = []

    var body: some View {
        ScrollView {
            if let record {
                VStack(alignment: .leading, spacing: 20) {
                    // 写真
                    if let photoUrl = record.photoUrl,
                       let url = photoStorageURL(path: photoUrl) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color(.systemGray5)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // 基本情報
                    VStack(alignment: .leading, spacing: 4) {
                        Text(record.subCategory).font(.caption).foregroundStyle(.secondary)
                        Text(record.storeName).font(.title3.bold())
                        Label(record.address, systemImage: "mappin")
                            .font(.caption).foregroundStyle(.secondary)
                        Text(record.visitedAt, style: .date)
                            .font(.caption).foregroundStyle(.secondary)
                    }

                    StarRatingView(rating: record.satisfaction, size: 24)

                    if !tags.isEmpty {
                        sectionBlock("選んだ理由") {
                            FlowLayout(spacing: 8) {
                                ForEach(tags) { tag in
                                    Text("#\(tag.tagName)")
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Color.accentColor.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    if let impression = record.impression, !impression.isEmpty {
                        sectionBlock("感想") { Text(impression) }
                    }

                    if let note = record.note, !note.isEmpty {
                        sectionBlock("備考") { Text(note).foregroundStyle(.secondary) }
                    }

                    let answers = [record.qaAnswer1, record.qaAnswer2, record.qaAnswer3]
                    let questions = [
                        "選ぶ前の期待と、実際の体験はどうでしたか？",
                        "この体験で、自分の好みについて気づいたことはありますか？",
                        "次回、同じ選び方をしますか？"
                    ]
                    let hasAnyAnswer = answers.compactMap { $0 }.contains { !$0.isEmpty }

                    if hasAnyAnswer {
                        sectionBlock("自分への問い") {
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(0..<3) { i in
                                    if let answer = answers[i], !answer.isEmpty {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Q\(i+1)  \(questions[i])")
                                                .font(.caption).foregroundStyle(.secondary)
                                            Text(answer)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            } else {
                ProgressView().padding(.top, 60)
            }
        }
        .navigationTitle("記録詳細")
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadRecord() }
    }

    private func loadRecord() async {
        record = try? await RecordRepository.fetchRecord(id: recordId)
        tags = (try? await RecordRepository.fetchTags(recordId: recordId)) ?? []
    }

    @ViewBuilder
    private func sectionBlock<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            content()
        }
    }

    private func photoStorageURL(path: String) -> URL? {
        let base = "https://\(Secrets.supabaseProjectID).supabase.co/storage/v1/object/public/"
        return URL(string: base + path)
    }
}
