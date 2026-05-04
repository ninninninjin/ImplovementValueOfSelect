import SwiftUI

struct FriendView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var vm = FriendViewModel()
    @State private var selectedTab = 0
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $selectedTab) {
                    Text("タイムライン").tag(0)
                    Text("フレンド一覧").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                Group {
                    if selectedTab == 0 {
                        timelineTab
                    } else {
                        friendListTab
                    }
                }
            }
            .navigationTitle("フレンド")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSearch = true } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .task {
                if let id = authVM.currentUserId { await vm.fetch(userId: id) }
            }
            .refreshable {
                if let id = authVM.currentUserId { await vm.fetch(userId: id) }
            }
            .sheet(isPresented: $showSearch) {
                FriendSearchView(vm: vm)
            }
        }
    }

    private var timelineTab: some View {
        Group {
            if vm.friendRecords.isEmpty {
                ContentUnavailableView("フレンドの記録がありません", systemImage: "person.2")
            } else {
                List(vm.friendRecords) { record in
                    FriendRecordRowView(record: record)
                }
                .listStyle(.plain)
            }
        }
    }

    private var friendListTab: some View {
        List {
            if !vm.pendingRequests.isEmpty {
                Section("申請が届いています") {
                    ForEach(vm.pendingRequests) { request in
                        HStack {
                            Text("ユーザーIDから取得")
                            Spacer()
                            Button("承認") {
                                if let id = authVM.currentUserId {
                                    Task { await vm.acceptRequest(friendshipId: request.id, userId: id) }
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                }
            }
            Section("フレンド \(vm.friends.count)人") {
                ForEach(vm.friends) { user in
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.title2).foregroundStyle(.secondary)
                        VStack(alignment: .leading) {
                            Text(user.displayName).font(.headline)
                            Text("@\(user.username)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}

struct FriendRecordRowView: View {
    let record: FriendRecord

    var body: some View {
        HStack(spacing: 12) {
            if let photoUrl = record.photoUrl,
               let url = URL(string: "https://\(Secrets.supabaseProjectID).supabase.co/storage/v1/object/public/" + photoUrl) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: { Color(.systemGray5) }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5)).frame(width: 60, height: 60)
                    .overlay(Image(systemName: "fork.knife").foregroundStyle(.secondary))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(record.user?.displayName ?? "").font(.caption).foregroundStyle(.secondary)
                Text(record.storeName).font(.headline)
                HStack {
                    Text(record.subCategory).font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Text(record.visitedAt, style: .date).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct FriendSearchView: View {
    @Bindable var vm: FriendViewModel
    @Environment(AuthViewModel.self) private var authVM
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.searchResults) { user in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(user.displayName).font(.headline)
                            Text("@\(user.username)").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("申請") {
                            if let myId = authVM.currentUserId {
                                Task { await vm.sendRequest(from: myId, to: user.id) }
                            }
                        }
                        .buttonStyle(.borderedProminent).controlSize(.small)
                    }
                }
            }
            .searchable(text: $vm.searchQuery, prompt: "ユーザー名を入力")
            .onChange(of: vm.searchQuery) { _, q in
                Task { await vm.searchUsers(query: q) }
            }
            .navigationTitle("フレンドを探す")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } } }
        }
    }
}
