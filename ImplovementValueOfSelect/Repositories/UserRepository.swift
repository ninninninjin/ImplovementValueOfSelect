import Supabase
import Foundation

struct UserRepository {

    // 自分のプロフィールを取得
    static func fetchMe(userId: UUID) async throws -> AppUser {
        try await supabase
            .from("users")
            .select()
            .eq("id", value: userId)
            .single()
            .execute()
            .value
    }

    // ユーザー名でユーザーを検索（フレンド申請用）
    static func search(username: String) async throws -> [AppUser] {
        try await supabase
            .from("users")
            .select()
            .ilike("username", value: "%\(username)%")
            .limit(20)
            .execute()
            .value
    }

    // プロフィールを更新
    static func update(userId: UUID, displayName: String, username: String) async throws {
        try await supabase
            .from("users")
            .update(["display_name": displayName, "username": username])
            .eq("id", value: userId)
            .execute()
    }

    // アバター画像をアップロード
    static func uploadAvatar(userId: UUID, imageData: Data) async throws -> String {
        let path = "avatars/\(userId).jpg"
        try await supabase.storage
            .from("avatars")
            .upload(path, data: imageData, options: FileOptions(contentType: "image/jpeg", upsert: true))
        return path
    }

    // ユーザーを作成（サインアップ後に呼ぶ）
    static func create(id: UUID, username: String, displayName: String) async throws {
        let user = AppUser(
            id: id,
            username: username,
            displayName: displayName,
            avatarUrl: nil,
            createdAt: Date()
        )
        try await supabase
            .from("users")
            .insert(user)
            .execute()
    }
}
