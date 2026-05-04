import Foundation

@Observable
class HomeViewModel {
    var records: [Record] = []
    var tags: [UUID: [RecordTag]] = [:]
    var isLoading = false

    func fetchRecords(userId: UUID) async {
        isLoading = true
        if let fetched = try? await RecordRepository.fetchMyRecords(userId: userId) {
            records = fetched
            await fetchTagsForAll(records: fetched)
        }
        isLoading = false
    }

    private func fetchTagsForAll(records: [Record]) async {
        await withTaskGroup(of: (UUID, [RecordTag]).self) { group in
            for record in records {
                group.addTask {
                    let t = (try? await RecordRepository.fetchTags(recordId: record.id)) ?? []
                    return (record.id, t)
                }
            }
            for await (id, t) in group {
                tags[id] = t
            }
        }
    }
}
