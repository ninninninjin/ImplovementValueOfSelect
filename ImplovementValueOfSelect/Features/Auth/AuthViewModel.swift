import Supabase
import Foundation

@Observable
class AuthViewModel {
    var isLoggedIn = false
    var currentUserId: UUID?
    var errorMessage: String?
    var isLoading = false

    init() {
        Task { await checkSession() }
    }

    func checkSession() async {
        if let session = try? await supabase.auth.session {
            currentUserId = session.user.id
            isLoggedIn = true
        }
    }

    func signUp(email: String, password: String, username: String, displayName: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await supabase.auth.signUp(email: email, password: password)
            let userId = response.user.id
            try await UserRepository.create(id: userId, username: username, displayName: displayName)
            currentUserId = userId
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let session = try await supabase.auth.signIn(email: email, password: password)
            currentUserId = session.user.id
            isLoggedIn = true
        } catch {
            errorMessage = "メールアドレスまたはパスワードが正しくありません"
        }
        isLoading = false
    }

    func signOut() async {
        try? await supabase.auth.signOut()
        isLoggedIn = false
        currentUserId = nil
    }
}
