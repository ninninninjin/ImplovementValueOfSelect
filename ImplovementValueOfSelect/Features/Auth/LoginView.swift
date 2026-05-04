import SwiftUI

struct LoginView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Text("ImprovSelect")
                    .font(.largeTitle.bold())

                Text("選択する自分を育てる")
                    .foregroundStyle(.secondary)

                Spacer()

                VStack(spacing: 12) {
                    TextField("メールアドレス", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    SecureField("パスワード", text: $password)
                        .textFieldStyle(.roundedBorder)
                }

                if let error = authVM.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                }

                Button {
                    Task { await authVM.signIn(email: email, password: password) }
                } label: {
                    Group {
                        if authVM.isLoading {
                            ProgressView()
                        } else {
                            Text("ログイン")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(email.isEmpty || password.isEmpty || authVM.isLoading)

                Button("アカウントを作成する") {
                    showSignUp = true
                }
                .foregroundStyle(.accentColor)

                Spacer()
            }
            .padding(.horizontal, 32)
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
        }
    }
}
