import Foundation

/// タグの保存・取得・更新・削除を抽象化するリポジトリ
protocol TagRepository {
    /// 保存済みのタグをすべて取得する
    /// - Returns: 保存済みのタグの配列。未保存の場合は空
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func readAll() throws -> [Tag]
    /// 識別子でタグを絞り込む
    /// - Parameter id: 取得するタグの識別子
    /// - Returns: 識別子が一致するタグの配列
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func readById(id: String) throws -> [Tag]
    /// タグの一覧を保存する（保存済みの内容は置き換わる）
    /// - Parameter tags: 保存するタグの配列
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func save(_ tags: [Tag]) throws
    /// 識別子が一致するタグを差し替える
    /// - Parameter tag: 差し替え後のタグ
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func update(_ tag: Tag) throws
    /// 識別子が一致するタグを削除する
    /// - Parameter tag: 削除するタグ
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func delete(_ tag: Tag) throws
}
