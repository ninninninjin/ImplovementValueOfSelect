import Supabase
import Foundation

struct FriendRepository {

    // 自分のフレンド一覧（承認済み）を取得
    static func fetchFriends(userId: UUID) async throws -> [AppUser] {
        // 自分が申請した or 申請されたどちらかで accepted のものを取得
        let asFriendships: [Friendship] = try await supabase
            .from("friendships")
            .select()
            .or("requester_id.eq.\(userId),addressee_id.eq.\(userId)")
            .eq("status", value: "accepted")
            .execute()
            .value

        let friendIds = asFriendships.map { friendship in
            friendship.requesterId == userId ? friendship.addresseeId : friendship.requesterId
        }

        guard !friendIds.isEmpty else { return [] }

        return try await supabase
            .from("users")
            .select()
            .in("id", values: friendIds)
            .execute()
            .value
    }

    // フレンドタイムライン用の記録を取得（公開情報のみ）
    static func fetchFriendRecords(friendIds: [UUID]) async throws -> [FriendRecord] {
        guard !friendIds.isEmpty else { return [] }

        return try await supabase
            .from("records")
            .select("id, user_id, sub_category, store_name, address, photo_url, visited_at, users(id, username, display_name, avatar_url)")
            .in("user_id", values: friendIds)
            .order("visited_at", ascending: false)
            .limit(50)
            .execute()
            .value
    }

    // フレンド申請を送る
    static func sendRequest(requesterId: UUID, addresseeId: UUID) async throws {
        let friendship = Friendship(
            id: UUID(),
            requesterId: requesterId,
            addresseeId: addresseeId,
            status: .pending,
            createdAt: Date()
        )
        try await supabase
            .from("friendships")
            .insert(friendship)
            .execute()
    }

    // フレンド申請を承認する
    static func acceptRequest(friendshipId: UUID) async throws {
        try await supabase
            .from("friendships")
            .update(["status": "accepted"])
            .eq("id", value: friendshipId)
            .execute()
    }

    // 受け取った申請一覧を取得
    static func fetchPendingRequests(userId: UUID) async throws -> [Friendship] {
        try await supabase
            .from("friendships")
            .select()
            .eq("addressee_id", value: userId)
            .eq("status", value: "pending")
            .execute()
            .value
    }
}
