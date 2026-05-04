import SwiftUI
import MapKit

struct MapView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var vm = MapViewModel()

    var body: some View {
        NavigationStack {
            Map(position: $vm.cameraPosition, selection: $vm.selectedRecord) {
                ForEach(vm.records) { record in
                    if let lat = record.latitude, let lng = record.longitude {
                        Annotation(record.storeName, coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Color.accentColor)
                        }
                        .tag(record)
                    }
                }
            }
            .mapControls { MapCompass(); MapScaleView() }
            .navigationTitle("私の選択マップ")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                if let record = vm.selectedRecord {
                    recordPreview(record: record)
                        .padding()
                        .background(.ultraThinMaterial)
                }
            }
            .task {
                if let id = authVM.currentUserId {
                    await vm.fetchRecords(userId: id)
                }
            }
        }
    }

    private func recordPreview(record: Record) -> some View {
        NavigationLink {
            RecordDetailView(recordId: record.id)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(record.subCategory).font(.caption).foregroundStyle(.secondary)
                    Text(record.storeName).font(.headline)
                    StarRatingView(rating: record.satisfaction, size: 14)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}
