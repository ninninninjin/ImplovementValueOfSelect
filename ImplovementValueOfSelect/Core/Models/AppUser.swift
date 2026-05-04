import Foundation

struct AppUser: Codable, Identifiable {
    let id: UUID
    var username: String
    var displayName: String
    var avatarUrl: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case displayName = "display_name"
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
    }
}
