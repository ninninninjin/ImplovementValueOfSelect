import Foundation

@Observable
class AnalysisViewModel {
    var records: [Record] = []
    var tags: [RecordTag] = []
    var isLoading = false

    // ジャンル別満足度平均（飲食のみなのでMVPは全体平均）
    var overallAverage: Double {
        guard !records.isEmpty else { return 0 }
        return Double(records.map(\.satisfaction).reduce(0, +)) / Double(records.count)
    }

    // タグ別満足度平均
    var satisfactionByTag: [(tag: String, average: Double, count: Int)] {
        var result: [(tag: String, average: Double, count: Int)] = []
        for tagCase in Tag.allCases {
            let tagName = tagCase.rawValue
            let taggedRecordIds = tags.filter { $0.tagName == tagName }.map(\.recordId)
            let taggedRecords = records.filter { taggedRecordIds.contains($0.id) }
            guard !taggedRecords.isEmpty else { continue }
            let avg = Double(taggedRecords.map(\.satisfaction).reduce(0, +)) / Double(taggedRecords.count)
            result.append((tag: tagName, average: avg, count: taggedRecords.count))
        }
        return result.sorted { $0.average > $1.average }
    }

    // 月別件数
    var countByMonth: [(month: String, count: Int)] {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月"
        let grouped = Dictionary(grouping: records) { formatter.string(from: $0.visitedAt) }
        return grouped.map { (month: $0.key, count: $0.value.count) }
            .sorted { $0.month < $1.month }
    }

    // 曜日別件数
    var countByWeekday: [(weekday: String, count: Int)] {
        let days = ["月", "火", "水", "木", "金", "土", "日"]
        var counts = Array(repeating: 0, count: 7)
        let calendar = Calendar.current
        for record in records {
            let wd = calendar.component(.weekday, from: record.visitedAt)
            let index = (wd + 5) % 7  // 月=0 … 日=6
            counts[index] += 1
        }
        return days.enumerated().map { (weekday: $1, count: counts[$0]) }
    }

    // 月平均件数
    var monthlyAverage: Double {
        guard !records.isEmpty else { return 0 }
        let months = Set(records.map { Calendar.current.component(.month, from: $0.visitedAt) })
        return Double(records.count) / Double(max(months.count, 1))
    }

    func fetch(userId: UUID) async {
        isLoading = true
        async let r = RecordRepository.fetchMyRecords(userId: userId)
        records = (try? await r) ?? []
        // 全記録のタグをまとめて取得
        var allTags: [RecordTag] = []
        for record in records {
            let t = (try? await RecordRepository.fetchTags(recordId: record.id)) ?? []
            allTags.append(contentsOf: t)
        }
        tags = allTags
        isLoading = false
    }
}
