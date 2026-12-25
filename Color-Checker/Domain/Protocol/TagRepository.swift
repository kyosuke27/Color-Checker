import Foundation

/// タグの保存・取得・更新・削除を抽象化するリポジトリ
protocol TagRepository {
    /// 保存済みのタグをすべて取得する
    /// - Returns: 保存済みのタグの配列。未保存の場合は空
    func readAll() -> [Tag]
    /// 識別子でタグを絞り込む
    /// - Parameter id: 取得するタグの識別子
    /// - Returns: 識別子が一致するタグの配列
    func readById(id: String) -> [Tag]
    /// タグの一覧を保存する（保存済みの内容は置き換わる）
    /// - Parameter tags: 保存するタグの配列
    func save(_ tags: [Tag])
    /// 識別子が一致するタグを差し替える
    /// - Parameter tag: 差し替え後のタグ
    func update(_ tag: Tag)
    /// 識別子が一致するタグを削除する
    /// - Parameter tag: 削除するタグ
    func delete(_ tag: Tag)
}
