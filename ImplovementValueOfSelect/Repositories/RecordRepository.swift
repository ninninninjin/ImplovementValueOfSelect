import Supabase
import Foundation

struct RecordRepository {

    // 自分の記録を新しい順に取得
    static func fetchMyRecords(userId: UUID) async throws -> [Record] {
        try await supabase
            .from("records")
            .select()
            .eq("user_id", value: userId)
            .order("visited_at", ascending: false)
            .execute()
            .value
    }

    // 記録を1件取得
    static func fetchRecord(id: UUID) async throws -> Record {
        try await supabase
            .from("records")
            .select()
            .eq("id", value: id)
            .single()
            .execute()
            .value
    }

    // 記録を保存
    static func insert(record: Record) async throws -> Record {
        try await supabase
            .from("records")
            .insert(record)
            .select()
            .single()
            .execute()
            .value
    }

    // タグを保存
    static func insertTags(recordId: UUID, tagNames: [String]) async throws {
        let tags = tagNames.map { RecordTag(id: UUID(), recordId: recordId, tagName: $0) }
        try await supabase
            .from("record_tags")
            .insert(tags)
            .execute()
    }

    // 記録に紐づくタグを取得
    static func fetchTags(recordId: UUID) async throws -> [RecordTag] {
        try await supabase
            .from("record_tags")
            .select()
            .eq("record_id", value: recordId)
            .execute()
            .value
    }

    // 写真をアップロードしてURLを返す
    static func uploadPhoto(userId: UUID, recordId: UUID, imageData: Data) async throws -> String {
        let path = "photos/\(userId)/\(recordId).jpg"
        try await supabase.storage
            .from("photos")
            .upload(path, data: imageData, options: FileOptions(contentType: "image/jpeg"))
        return path
    }
}
