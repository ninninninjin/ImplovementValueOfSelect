import Foundation

struct RecordTag: Codable, Identifiable {
    let id: UUID
    let recordId: UUID
    let tagName: String

    enum CodingKeys: String, CodingKey {
        case id
        case recordId = "record_id"
        case tagName = "tag_name"
    }
}

// アプリ定義の10タグ
enum Tag: String, CaseIterable {
    case atmosphere   = "雰囲気で選んだ"
    case mood         = "気分で選んだ"
    case nearby       = "近かった"
    case specialDay   = "記念日・特別な日"
    case longWanted   = "前から気になっていた"
    case searchedApp  = "食べログ等で検索した"
    case seenOnSNS    = "SNSで見た"
    case recommended  = "友人・知人に聞いた"
    case visitedBefore = "過去に行って良かった"
    case highRating   = "口コミ評価が高かった"
}
