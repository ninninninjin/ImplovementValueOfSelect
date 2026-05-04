import MapKit
import Foundation

@Observable
class MapViewModel {
    var records: [Record] = []
    var selectedRecord: Record?
    var cameraPosition: MapCameraPosition = .automatic

    func fetchRecords(userId: UUID) async {
        records = (try? await RecordRepository.fetchMyRecords(userId: userId)) ?? []
    }
}
