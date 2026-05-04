import Foundation

struct Friendship: Codable, Identifiable {
    let id: UUID
    let requesterId: UUID
    let addresseeId: UUID
    var status: FriendshipStatus
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case requesterId = "requester_id"
        case addresseeId = "addressee_id"
        case status
        case createdAt = "created_at"
    }
}

enum FriendshipStatus: String, Codable {
    case pending  = "pending"
    case accepted = "accepted"
}

// フレンドTLに表示するための公開情報（満足度・感想・タグは含まない）
struct FriendRecord: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let subCategory: String
    let storeName: String
    let address: String
    let photoUrl: String?
    let visitedAt: Date
    var user: AppUser?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case subCategory = "sub_category"
        case storeName = "store_name"
        case address
        case photoUrl = "photo_url"
        case visitedAt = "visited_at"
        case user
    }
}
