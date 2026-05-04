import SwiftUI

struct SignUpView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var email = ""
    @State private var password = ""
    @State private var passwordConfirm = ""
    @State private var username = ""
    @State private var displayName = ""

    private var passwordMismatch: Bool {
        !passwordConfirm.isEmpty && password != passwordConfirm
    }

    private var canSubmit: Bool {
        !email.isEmpty && password.count >= 6 && !passwordMismatch
            && !username.isEmpty && !displayName.isEmpty && !authVM.isLoading
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("アカウント作成")
                    .font(.title2.bold())
                    .padding(.top, 16)

                VStack(alignment: .leading, spacing: 4) {
                    Text("表示名").font(.caption).foregroundStyle(.secondary)
                    TextField("例：田中 太郎", text: $displayName)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("ユーザー名（@）").font(.caption).foregroundStyle(.secondary)
                    TextField("例：tanaka_taro", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("メールアドレス").font(.caption).foregroundStyle(.secondary)
                    TextField("example@email.com", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("パスワード（6文字以上）").font(.caption).foregroundStyle(.secondary)
                    SecureField("パスワード", text: $password)
                        .textFieldStyle(.roundedBorder)
                    SecureField("パスワード（確認）", text: $passwordConfirm)
                        .textFieldStyle(.roundedBorder)
                    if passwordMismatch {
                        Text("パスワードが一致しません").font(.caption).foregroundStyle(.red)
                    }
                }

                if let error = authVM.errorMessage {
                    Text(error).foregroundStyle(.red).font(.caption)
                }

                Button {
                    Task { await authVM.signUp(email: email, password: password, username: username, displayName: displayName) }
                } label: {
                    Group {
                        if authVM.isLoading { ProgressView() }
                        else { Text("登録する") }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canSubmit ? Color.accentColor : Color.gray)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(!canSubmit)
            }
            .padding(.horizontal, 32)
        }
    }
}
