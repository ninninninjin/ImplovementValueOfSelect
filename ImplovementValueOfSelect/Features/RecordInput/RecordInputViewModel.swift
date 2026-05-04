import SwiftUI
import MapKit

@Observable
class RecordInputViewModel {
    // Step1
    var subCategory: SubCategory?
    var storeName = ""
    var address = ""
    var latitude: Double?
    var longitude: Double?
    var storeSearchResults: [MKMapItem] = []

    // Step2
    var selectedTags: Set<String> = []
    var customTag = ""
    var note = ""

    // Step3
    var satisfaction: Int = 0
    var impression = ""
    var selectedImageData: Data?

    // Step4
    var qaAnswer1 = ""
    var qaAnswer2 = ""
    var qaAnswer3 = ""

    var isLoading = false
    var errorMessage: String?

    // Step1: 次へボタンの活性条件
    var canProceedStep1: Bool {
        subCategory != nil && !storeName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // Step3: 次へボタンの活性条件（満足度は必須）
    var canProceedStep3: Bool {
        satisfaction > 0
    }

    // 店名からMapKitで候補を検索
    func searchStore(query: String) async {
        guard query.count >= 2 else {
            storeSearchResults = []
            return
        }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = .pointOfInterest
        let search = MKLocalSearch(request: request)
        if let response = try? await search.start() {
            storeSearchResults = response.mapItems
        }
    }

    // 候補を選択したとき
    func selectStore(_ item: MKMapItem) {
        storeName = item.name ?? storeName
        address = [
            item.placemark.thoroughfare,
            item.placemark.locality,
            item.placemark.administrativeArea
        ].compactMap { $0 }.joined(separator: " ")
        latitude = item.placemark.coordinate.latitude
        longitude = item.placemark.coordinate.longitude
        storeSearchResults = []
    }

    // 保存実行
    func save(userId: UUID) async -> Record? {
        isLoading = true
        errorMessage = nil
        do {
            var photoUrl: String? = nil
            let recordId = UUID()

            if let imageData = selectedImageData {
                photoUrl = try await RecordRepository.uploadPhoto(
                    userId: userId, recordId: recordId, imageData: imageData
                )
            }

            var record = Record(
                id: recordId,
                userId: userId,
                category: "飲食",
                subCategory: subCategory?.rawValue ?? "",
                storeName: storeName,
                address: address,
                latitude: latitude,
                longitude: longitude,
                satisfaction: satisfaction,
                note: note.isEmpty ? nil : note,
                impression: impression.isEmpty ? nil : impression,
                photoUrl: photoUrl,
                qaAnswer1: qaAnswer1.isEmpty ? nil : qaAnswer1,
                qaAnswer2: qaAnswer2.isEmpty ? nil : qaAnswer2,
                qaAnswer3: qaAnswer3.isEmpty ? nil : qaAnswer3,
                visitedAt: Date(),
                createdAt: Date()
            )

            record = try await RecordRepository.insert(record: record)

            var tagsToSave = Array(selectedTags)
            if !customTag.trimmingCharacters(in: .whitespaces).isEmpty {
                tagsToSave.append(customTag.trimmingCharacters(in: .whitespaces))
            }
            if !tagsToSave.isEmpty {
                try await RecordRepository.insertTags(recordId: record.id, tagNames: tagsToSave)
            }

            isLoading = false
            return record
        } catch {
            errorMessage = "保存に失敗しました。もう一度お試しください。"
            isLoading = false
            return nil
        }
    }
}
