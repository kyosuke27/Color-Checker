import Foundation

/// 色を分類するタグ
struct Tag: Codable, Identifiable {
    /// タグの識別子
    let id: String
    /// タグの表示名
    let tagName: String
}
