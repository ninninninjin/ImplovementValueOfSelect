import SwiftUI
import PhotosUI

struct ProfileEditView: View {
    let user: AppUser
    @Environment(AuthViewModel.self) private var authVM
    @Environment(\.dismiss) private var dismiss
    @State private var displayName: String
    @State private var username: String
    @State private var photoItem: PhotosPickerItem?
    @State private var isLoading = false
    @State private var errorMessage: String?

    init(user: AppUser) {
        self.user = user
        _displayName = State(initialValue: user.displayName)
        _username = State(initialValue: user.username)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        HStack {
                            Spacer()
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 72, height: 72)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                    Text("写真を変更")
                        .frame(maxWidth: .infinity)
                        .font(.caption)
                        .foregroundStyle(.accentColor)
                }

                Section("プロフィール") {
                    LabeledContent("表示名") {
                        TextField("表示名", text: $displayName)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("ユーザー名 @") {
                        TextField("username", text: $username)
                            .multilineTextAlignment(.trailing)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                }

                if let error = errorMessage {
                    Section {
                        Text(error).foregroundStyle(.red).font(.caption)
                    }
                }

                Section {
                    Button("アカウントを削除する", role: .destructive) {
                        // 削除フローは実装時に検討
                    }
                }
            }
            .navigationTitle("プロフィール編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { Task { await save() } }
                        .disabled(isLoading || displayName.isEmpty || username.isEmpty)
                }
            }
        }
    }

    private func save() async {
        guard let id = authVM.currentUserId else { return }
        isLoading = true
        do {
            if let photoItem,
               let data = try? await photoItem.loadTransferable(type: Data.self) {
                _ = try await UserRepository.uploadAvatar(userId: id, imageData: data)
            }
            try await UserRepository.update(userId: id, displayName: displayName, username: username)
            dismiss()
        } catch {
            errorMessage = "保存に失敗しました"
        }
        isLoading = false
    }
}
