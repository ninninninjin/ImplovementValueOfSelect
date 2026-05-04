import Foundation

struct Record: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var category: String
    var subCategory: String
    var storeName: String
    var address: String
    var latitude: Double?
    var longitude: Double?
    var satisfaction: Int          // 1〜5
    var note: String?
    var impression: String?
    var photoUrl: String?
    var qaAnswer1: String?
    var qaAnswer2: String?
    var qaAnswer3: String?
    var visitedAt: Date
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case category
        case subCategory = "sub_category"
        case storeName = "store_name"
        case address
        case latitude
        case longitude
        case satisfaction
        case note
        case impression
        case photoUrl = "photo_url"
        case qaAnswer1 = "qa_answer_1"
        case qaAnswer2 = "qa_answer_2"
        case qaAnswer3 = "qa_answer_3"
        case visitedAt = "visited_at"
        case createdAt = "created_at"
    }
}

// 詳細カテゴリの選択肢
enum SubCategory: String, CaseIterable {
    case ramen      = "ラーメン"
    case cafe       = "カフェ"
    case izakaya    = "居酒屋"
    case restaurant = "レストラン"
    case sushi      = "寿司"
    case yakiniku   = "焼肉"
    case italian    = "イタリアン"
    case chinese    = "中華"
    case other      = "その他"
}
