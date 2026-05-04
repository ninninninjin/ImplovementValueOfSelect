import SwiftUI

struct HomeView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var vm = HomeViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView()
                } else if vm.records.isEmpty {
                    ContentUnavailableView(
                        "まだ記録がありません",
                        systemImage: "fork.knife",
                        description: Text("＋ボタンで最初の選択を記録しよう")
                    )
                } else {
                    recordList
                }
            }
            .navigationTitle("My Timeline")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        ProfileView()
                    } label: {
                        Image(systemName: "person.circle")
                    }
                }
            }
            .task {
                if let id = authVM.currentUserId {
                    await vm.fetchRecords(userId: id)
                }
            }
        }
    }

    private var recordList: some View {
        List {
            ForEach(groupedByMonth, id: \.key) { month, records in
                Section(header: Text(month)) {
                    ForEach(records) { record in
                        NavigationLink {
                            RecordDetailView(recordId: record.id)
                        } label: {
                            RecordRowView(record: record, tags: vm.tags[record.id] ?? [])
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var groupedByMonth: [(key: String, value: [Record])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        let grouped = Dictionary(grouping: vm.records) {
            formatter.string(from: $0.visitedAt)
        }
        return grouped.sorted { $0.key > $1.key }.map { (key: $0.key, value: $0.value) }
    }
}
