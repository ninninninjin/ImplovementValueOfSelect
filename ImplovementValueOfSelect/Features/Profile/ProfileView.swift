import SwiftUI

struct ProfileView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var user: AppUser?
    @State private var recordCount = 0
    @State private var averageSatisfaction = 0.0
    @State private var showEdit = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // アイコン・名前
                VStack(spacing: 8) {
                    avatarView
                    Text(user?.displayName ?? "").font(.title2.bold())
                    Text("@\(user?.username ?? "")").foregroundStyle(.secondary)
                }
                .padding(.top)

                Divider()

                // 統計
                HStack(spacing: 40) {
                    statView(value: "\(recordCount)件", label: "記録数")
                    statView(value: String(format: "★ %.1f", averageSatisfaction), label: "累計満足度")
                }

                Divider()

                Button("ログアウト", role: .destructive) {
                    Task { await authVM.signOut() }
                }
            }
            .padding()
        }
        .navigationTitle("プロフィール")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("編集") { showEdit = true }
            }
        }
        .sheet(isPresented: $showEdit) {
            if let user { ProfileEditView(user: user) }
        }
        .task { await loadProfile() }
    }

    private var avatarView: some View {
        Group {
            if let url = user?.avatarUrl, let imageURL = URL(string: url) {
                AsyncImage(url: imageURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: { Color(.systemGray4) }
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable().foregroundStyle(.secondary)
            }
        }
        .frame(width: 80, height: 80)
        .clipShape(Circle())
    }

    private func statView(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func loadProfile() async {
        guard let id = authVM.currentUserId else { return }
        user = try? await UserRepository.fetchMe(userId: id)
        let records = (try? await RecordRepository.fetchMyRecords(userId: id)) ?? []
        recordCount = records.count
        if !records.isEmpty {
            averageSatisfaction = Double(records.map(\.satisfaction).reduce(0, +)) / Double(records.count)
        }
    }
}
