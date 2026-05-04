import SwiftUI

struct RecordCompletionView: View {
    let record: Record
    let onDone: () -> Void
    @State private var showDetail = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)

            VStack(spacing: 8) {
                Text("記録しました！")
                    .font(.title2.bold())
                Text("今日のあなたの選択が\n積み重なっていきます")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(record.subCategory).font(.caption).foregroundStyle(.secondary)
                Text(record.storeName).font(.headline)
                StarRatingView(rating: record.satisfaction, size: 20)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)

            Spacer()

            VStack(spacing: 12) {
                NavigationLink("記録を確認する") {
                    RecordDetailView(recordId: record.id)
                }
                .buttonStyle(PrimaryButtonStyle())

                Button("ホームへ戻る", action: onDone)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
        }
        .navigationBarBackButtonHidden()
    }
}
