import Foundation

/// タグをローカルファイルへ保存・取得するリポジトリの実装
struct TagRepositoryImpl: TagRepository {
    /// ファイルの読み書きを行う部品
    let iosManager: IOSFileManger
    /// タグを保存するファイル名
    let fileName = "Tags"

    /// リポジトリを初期化する
    /// - Parameter iosManager: ファイルの読み書きを行う部品（テストでは差し替える）
    init(iosManager: IOSFileManger = IOSFileMangerImpl()) {
        self.iosManager = iosManager
    }

    /// 保存済みのタグをすべて取得する
    /// - Returns: 保存済みのタグの配列。未保存の場合は空
    /// - Throws: 読み込みに失敗した場合は `FileException`
    func readAll() throws -> [Tag] {
        do {
            return try iosManager.getData(fileName: fileName)
        } catch FileException.fileNotFound {
            // 未保存の場合だけ空として扱う
            return []
        }
    }

    /// 識別子でタグを絞り込む
    /// - Parameter id: 取得するタグの識別子
    /// - Returns: 識別子が一致するタグの配列。未保存の場合は空
    /// - Throws: 読み込みに失敗した場合は `FileException`
    func readById(id: String) throws -> [Tag] {
        try readAll().filter { $0.id == id }
    }

    /// タグの一覧を保存する（保存済みの内容は置き換わる）
    /// - Parameter tags: 保存するタグの配列
    /// - Throws: 保存に失敗した場合は `FileException`
    func save(_ tags: [Tag]) throws {
        try iosManager.saveData(fileName: fileName, data: tags)
    }

    /// 識別子が一致するタグを差し替える（該当がなければ何もしない）
    /// - Parameter tag: 差し替え後のタグ
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func update(_ tag: Tag) throws {
        var tags = try readAll()
        guard let index = tags.firstIndex(where: { $0.id == tag.id }) else { return }
        tags[index] = tag
        try save(tags)
    }

    /// 識別子が一致するタグを削除する（該当がなければ何もしない）
    /// - Parameter tag: 削除するタグ
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func delete(_ tag: Tag) throws {
        try save(readAll().filter { $0.id != tag.id })
    }
}
